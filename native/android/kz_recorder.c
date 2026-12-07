// SPDX-License-Identifier: AGPL-3.0-only

#include "kz_recorder.h"

#include <media/NdkMediaFormat.h>
#include <media/NdkMediaCodec.h>
#include <android/api-level.h>

#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#define KZ_REC_FLAG_KEY_FRAME 1 // AMEDIACODEC_BUFFER_FLAG_KEY_FRAME (API 26 name)
#define KZ_AAC_BITRATE 160000
#define KZ_PCM_CAP (48000 * 2 * 2) // 1 s of 48 kHz stereo; more than that is dropped

static int64_t now_us(void)
{
	struct timespec ts;
	clock_gettime(CLOCK_MONOTONIC, &ts);
	return (int64_t)ts.tv_sec * 1000000 + ts.tv_nsec / 1000;
}

// ---------------------------------------------------------------- Annex-B walking

typedef struct { const uint8_t *p; size_t len; } Nal;

// Index just past the next 00 00 01 at or after i, or size if none.
static size_t find_start(const uint8_t *buf, size_t size, size_t i)
{
	while(i + 3 <= size && !(buf[i] == 0 && buf[i + 1] == 0 && buf[i + 2] == 1))
		i++;
	return i + 3 <= size ? i + 3 : size;
}

// End of the NAL that starts at start (next 00 00 00 / 00 00 01, or size).
static size_t find_end(const uint8_t *buf, size_t size, size_t start)
{
	size_t j = start;
	while(j + 3 <= size && !(buf[j] == 0 && buf[j + 1] == 0 && (buf[j + 2] == 1 || buf[j + 2] == 0)))
		j++;
	return j + 3 <= size ? j : size;
}

// Finds the next NAL after *pos. Returns false at the end. Trailing zero bytes are trimmed.
static bool next_nal(const uint8_t *buf, size_t size, size_t *pos, Nal *out)
{
	size_t start = find_start(buf, size, *pos);
	if(start >= size)
		return false;
	size_t end = find_end(buf, size, start);
	*pos = end;
	while(end > start && buf[end - 1] == 0)
		end--;
	out->p = buf + start;
	out->len = end - start;
	return true;
}

static int nal_type(bool hevc, const Nal *n)
{
	if(n->len < 1)
		return -1;
	return hevc ? (n->p[0] >> 1) & 0x3f : n->p[0] & 0x1f;
}

static bool is_param_set(bool hevc, int t) { return hevc ? (t >= 32 && t <= 34) : (t == 7 || t == 8); }
static bool is_vcl(bool hevc, int t) { return hevc ? (t >= 0 && t <= 31) : (t >= 1 && t <= 5); }
static bool is_irap(bool hevc, int t) { return hevc ? (t >= 16 && t <= 21) : t == 5; }

static void append_nal(uint8_t **dst, size_t *len, const Nal *n)
{
	uint8_t *nb = realloc(*dst, *len + 4 + n->len);
	if(!nb)
		return;
	nb[*len] = 0; nb[*len + 1] = 0; nb[*len + 2] = 0; nb[*len + 3] = 1;
	memcpy(nb + *len + 4, n->p, n->len);
	*dst = nb;
	*len += 4 + n->len;
}

// ---------------------------------------------------------------- replay buffer

#define REPLAY_KEEP_US (30LL * 1000000)       // seconds kept
#define REPLAY_IDR_EVERY_US (10LL * 1000000)  // ask for a keyframe this often so old parts can be cut
#define REPLAY_MAX_BYTES ((size_t)160 << 20)  // hard memory cap

typedef struct kz_replay_sample_t
{
	struct kz_replay_sample_t *next;
	int64_t t_us;
	bool video, key;
	size_t size;
	uint8_t data[];
} ReplaySample;

static void replay_clear_locked(KzRecorder *rec)
{
	ReplaySample *s = rec->replay_head;
	while(s)
	{
		ReplaySample *n = s->next;
		free(s);
		s = n;
	}
	rec->replay_head = rec->replay_tail = NULL;
	rec->replay_bytes = 0;
}

static void replay_pop_locked(KzRecorder *rec)
{
	ReplaySample *s = rec->replay_head;
	if(!s)
		return;
	rec->replay_head = s->next;
	if(!rec->replay_head)
		rec->replay_tail = NULL;
	rec->replay_bytes -= s->size;
	free(s);
}

// Drops whole keyframe groups from the front while the next group still covers 30 s, or memory is over the cap.
static void replay_trim_locked(KzRecorder *rec, int64_t now)
{
	while(rec->replay_head)
	{
		ReplaySample *next_key = NULL;
		for(ReplaySample *s = rec->replay_head->next; s; s = s->next)
			if(s->video && s->key) { next_key = s; break; }
		bool over = rec->replay_bytes > REPLAY_MAX_BYTES;
		if(!next_key)
		{
			if(over)
				replay_clear_locked(rec);
			return;
		}
		if(!over && next_key->t_us > now - REPLAY_KEEP_US)
			return;
		while(rec->replay_head != next_key)
			replay_pop_locked(rec);
	}
}

static void replay_push_at_locked(KzRecorder *rec, bool video, bool key, const uint8_t *buf, size_t size, int64_t t_us)
{
	if(!rec->replay_head && !(video && key))
		return; // the buffer must start at a keyframe
	ReplaySample *s = malloc(sizeof(ReplaySample) + size);
	if(!s)
		return;
	s->next = NULL;
	s->t_us = t_us;
	s->video = video;
	s->key = key;
	s->size = size;
	memcpy(s->data, buf, size);
	if(rec->replay_tail)
		rec->replay_tail->next = s;
	else
		rec->replay_head = s;
	rec->replay_tail = s;
	rec->replay_bytes += size;
	if(video && key)
		replay_trim_locked(rec, s->t_us);
	else if(rec->replay_bytes > REPLAY_MAX_BYTES)
		replay_trim_locked(rec, s->t_us);
}

static void replay_push_locked(KzRecorder *rec, bool video, bool key, const uint8_t *buf, size_t size)
{
	replay_push_at_locked(rec, video, key, buf, size, now_us());
}

static void *aac_thread_func(void *user);

// ---------------------------------------------------------------- lifecycle

ChiakiErrorCode kz_recorder_init(KzRecorder *rec, ChiakiLog *log, bool hevc, int32_t width, int32_t height)
{
	memset(rec, 0, sizeof(*rec));
	rec->log = log;
	rec->hevc = hevc;
	rec->width = width;
	rec->height = height;
	rec->fd = -1;
	atomic_init(&rec->audio_wanted, false);
	ChiakiErrorCode err = chiaki_mutex_init(&rec->mutex, false);
	if(err != CHIAKI_ERR_SUCCESS)
		return err;
	chiaki_mutex_init(&rec->pcm_mutex, false);
	chiaki_cond_init(&rec->pcm_cond);
	rec->pcm_buf = malloc(KZ_PCM_CAP);
	if(rec->pcm_buf && chiaki_thread_create(&rec->aac_thread, aac_thread_func, rec) == CHIAKI_ERR_SUCCESS)
		rec->aac_thread_ok = true;
	else
		CHIAKI_LOGW(log, "Recorder: audio encoder thread not started, recordings will be silent");
	return CHIAKI_ERR_SUCCESS;
}

static uint64_t stop_locked(KzRecorder *rec)
{
	if(!rec->muxer)
		return 0;
	uint64_t frames = rec->started ? rec->frames : 0;
	if(rec->started)
	{
		media_status_t r = AMediaMuxer_stop(rec->muxer);
		if(r != AMEDIA_OK)
		{
			CHIAKI_LOGE(rec->log, "Recorder: muxer stop failed: %d", (int)r);
			frames = 0;
		}
	}
	AMediaMuxer_delete(rec->muxer);
	rec->muxer = NULL;
	atomic_store(&rec->audio_wanted, rec->replay_on);
	if(rec->fd >= 0)
		close(rec->fd);
	rec->fd = -1;
	rec->started = false;
	CHIAKI_LOGI(rec->log, "Recorder: stopped, %llu frames", (unsigned long long)frames);
	return frames;
}

void kz_recorder_fini(KzRecorder *rec)
{
	// Stop the encoder thread first (it takes the recorder lock to hand over AAC frames).
	if(rec->aac_thread_ok)
	{
		chiaki_mutex_lock(&rec->pcm_mutex);
		rec->aac_quit = true;
		chiaki_mutex_unlock(&rec->pcm_mutex);
		chiaki_cond_signal(&rec->pcm_cond);
		chiaki_thread_join(&rec->aac_thread, NULL);
		rec->aac_thread_ok = false;
	}
	chiaki_cond_fini(&rec->pcm_cond);
	chiaki_mutex_fini(&rec->pcm_mutex);
	free(rec->pcm_buf);
	rec->pcm_buf = NULL;
	chiaki_mutex_lock(&rec->mutex);
	stop_locked(rec);
	replay_clear_locked(rec);
	free(rec->param_sets);
	rec->param_sets = NULL;
	chiaki_mutex_unlock(&rec->mutex);
	chiaki_mutex_fini(&rec->mutex);
}

bool kz_recorder_start(KzRecorder *rec, int fd)
{
	chiaki_mutex_lock(&rec->mutex);
	stop_locked(rec);
	rec->muxer = AMediaMuxer_new(fd, AMEDIAMUXER_OUTPUT_FORMAT_MPEG_4);
	atomic_store(&rec->audio_wanted, rec->muxer != NULL || rec->replay_on);
	if(!rec->muxer)
	{
		CHIAKI_LOGE(rec->log, "Recorder: AMediaMuxer_new failed");
		close(fd);
		chiaki_mutex_unlock(&rec->mutex);
		return false;
	}
	rec->fd = fd;
	rec->started = false;
	rec->frames = 0;
	rec->video_track = rec->audio_track = -1;
	CHIAKI_LOGI(rec->log, "Recorder: armed, waiting for keyframe");
	chiaki_mutex_unlock(&rec->mutex);
	return true;
}

bool kz_recorder_active(KzRecorder *rec)
{
	chiaki_mutex_lock(&rec->mutex);
	bool r = rec->muxer != NULL;
	chiaki_mutex_unlock(&rec->mutex);
	return r;
}

uint64_t kz_recorder_stop(KzRecorder *rec)
{
	chiaki_mutex_lock(&rec->mutex);
	uint64_t r = stop_locked(rec);
	chiaki_mutex_unlock(&rec->mutex);
	return r;
}

// ---------------------------------------------------------------- muxer setup on first keyframe

static bool add_tracks_locked(KzRecorder *rec, AMediaMuxer *muxer, ssize_t *video_track, ssize_t *audio_track)
{
	AMediaFormat *vf = AMediaFormat_new();
	AMediaFormat_setString(vf, AMEDIAFORMAT_KEY_MIME, rec->hevc ? "video/hevc" : "video/avc");
	AMediaFormat_setInt32(vf, AMEDIAFORMAT_KEY_WIDTH, rec->width);
	AMediaFormat_setInt32(vf, AMEDIAFORMAT_KEY_HEIGHT, rec->height);
	if(rec->hevc)
		AMediaFormat_setBuffer(vf, "csd-0", rec->param_sets, rec->param_sets_len);
	else
	{
		// csd-0 = SPS, csd-1 = PPS (each with start code)
		uint8_t *sps = NULL, *pps = NULL;
		size_t sps_len = 0, pps_len = 0, pos = 0;
		Nal n;
		while(next_nal(rec->param_sets, rec->param_sets_len, &pos, &n))
		{
			int t = nal_type(false, &n);
			if(t == 7 && !sps) append_nal(&sps, &sps_len, &n);
			if(t == 8 && !pps) append_nal(&pps, &pps_len, &n);
		}
		if(sps) AMediaFormat_setBuffer(vf, "csd-0", sps, sps_len);
		if(pps) AMediaFormat_setBuffer(vf, "csd-1", pps, pps_len);
		free(sps);
		free(pps);
	}
	*video_track = AMediaMuxer_addTrack(muxer, vf);
	AMediaFormat_delete(vf);
	if(*video_track < 0)
	{
		CHIAKI_LOGE(rec->log, "Recorder: adding video track failed");
		return false;
	}

	// AAC-LC (encoded from the decoded PCM, see kz_recorder_pcm). csd-0 = AudioSpecificConfig.
	if(rec->audio_channels && rec->aac_ready)
	{
		static const uint32_t rates[] = { 96000, 88200, 64000, 48000, 44100, 32000, 24000, 22050, 16000, 12000, 11025, 8000 };
		uint32_t fi = 3;
		for(uint32_t i = 0; i < sizeof(rates) / sizeof(rates[0]); i++)
			if(rates[i] == rec->audio_rate) { fi = i; break; }
		uint16_t asc = (uint16_t)((2u << 11) | (fi << 7) | ((rec->audio_channels & 0xf) << 3));
		uint8_t csd[2] = { (uint8_t)(asc >> 8), (uint8_t)asc };
		AMediaFormat *af = AMediaFormat_new();
		AMediaFormat_setString(af, AMEDIAFORMAT_KEY_MIME, "audio/mp4a-latm");
		AMediaFormat_setInt32(af, AMEDIAFORMAT_KEY_CHANNEL_COUNT, (int32_t)rec->audio_channels);
		AMediaFormat_setInt32(af, AMEDIAFORMAT_KEY_SAMPLE_RATE, (int32_t)rec->audio_rate);
		AMediaFormat_setInt32(af, AMEDIAFORMAT_KEY_BIT_RATE, KZ_AAC_BITRATE);
		AMediaFormat_setInt32(af, AMEDIAFORMAT_KEY_AAC_PROFILE, 2);
		AMediaFormat_setBuffer(af, "csd-0", csd, sizeof(csd));
		*audio_track = AMediaMuxer_addTrack(muxer, af);
		AMediaFormat_delete(af);
		if(*audio_track < 0)
			CHIAKI_LOGW(rec->log, "Recorder: adding audio track failed, video only");
	}
	else
		CHIAKI_LOGW(rec->log, "Recorder: no audio yet (header %u ch, encoder %s), video only",
				rec->audio_channels, rec->aac_ready ? "ok" : "none");

	return true;
}

static bool begin_locked(KzRecorder *rec)
{
	if(!add_tracks_locked(rec, rec->muxer, &rec->video_track, &rec->audio_track))
		return false;
	media_status_t r = AMediaMuxer_start(rec->muxer);
	if(r != AMEDIA_OK)
	{
		CHIAKI_LOGE(rec->log, "Recorder: muxer start failed: %d", (int)r);
		return false;
	}
	rec->started = true;
	rec->t0_us = now_us();
	rec->last_video_us = rec->last_audio_us = -1;
	CHIAKI_LOGI(rec->log, "Recorder: started (%s, audio %s)", rec->hevc ? "hevc" : "h264", rec->audio_track >= 0 ? "aac" : "none");
	return true;
}

// ---------------------------------------------------------------- taps

void kz_recorder_video(KzRecorder *rec, const uint8_t *buf, size_t size)
{
	// Look at the NALs in front of the first slice: param sets (cache them) and the slice type.
	// Stops at the first slice so the (large) slice data is never scanned.
	size_t pos = 0;
	uint8_t *ps = NULL;
	size_t ps_len = 0;
	int slice_type = -1;
	while(1)
	{
		size_t start = find_start(buf, size, pos);
		if(start >= size)
			break;
		Nal n = { buf + start, 1 };
		int t = nal_type(rec->hevc, &n);
		if(is_vcl(rec->hevc, t))
		{
			slice_type = t;
			break;
		}
		size_t end = find_end(buf, size, start);
		pos = end;
		if(is_param_set(rec->hevc, t))
		{
			while(end > start && buf[end - 1] == 0)
				end--;
			n.len = end - start;
			append_nal(&ps, &ps_len, &n);
		}
	}

	chiaki_mutex_lock(&rec->mutex);
	if(ps)
	{
		free(rec->param_sets);
		rec->param_sets = ps;
		rec->param_sets_len = ps_len;
	}
	if(slice_type < 0)
		goto beach;
	bool key = is_irap(rec->hevc, slice_type);
	if(rec->replay_on && (!key || rec->param_sets))
		replay_push_locked(rec, true, key, buf, size);
	if(!rec->muxer)
		goto beach;

	if(!rec->started)
	{
		if(!key || !rec->param_sets)
			goto beach;
		if(!begin_locked(rec))
		{
			stop_locked(rec);
			goto beach;
		}
	}

	int64_t pts = now_us() - rec->t0_us;
	if(pts <= rec->last_video_us)
		pts = rec->last_video_us + 1;
	rec->last_video_us = pts;
	AMediaCodecBufferInfo info = { .offset = 0, .size = (int32_t)size, .presentationTimeUs = pts, .flags = key ? KZ_REC_FLAG_KEY_FRAME : 0 };
	if(AMediaMuxer_writeSampleData(rec->muxer, (size_t)rec->video_track, buf, &info) == AMEDIA_OK)
		rec->frames++;

beach:
	chiaki_mutex_unlock(&rec->mutex);
}

void kz_recorder_audio_header(KzRecorder *rec, uint32_t channels, uint32_t rate)
{
	chiaki_mutex_lock(&rec->mutex);
	rec->audio_channels = channels;
	rec->audio_rate = rate;
	chiaki_mutex_unlock(&rec->mutex);
}

static AMediaCodec *aac_open(KzRecorder *rec, uint32_t channels, uint32_t rate)
{
	AMediaCodec *c = AMediaCodec_createEncoderByType("audio/mp4a-latm");
	if(!c)
	{
		CHIAKI_LOGE(rec->log, "Recorder: no AAC encoder, video only");
		return NULL;
	}
	AMediaFormat *f = AMediaFormat_new();
	AMediaFormat_setString(f, AMEDIAFORMAT_KEY_MIME, "audio/mp4a-latm");
	AMediaFormat_setInt32(f, AMEDIAFORMAT_KEY_CHANNEL_COUNT, (int32_t)channels);
	AMediaFormat_setInt32(f, AMEDIAFORMAT_KEY_SAMPLE_RATE, (int32_t)rate);
	AMediaFormat_setInt32(f, AMEDIAFORMAT_KEY_BIT_RATE, KZ_AAC_BITRATE);
	AMediaFormat_setInt32(f, AMEDIAFORMAT_KEY_AAC_PROFILE, 2);
	AMediaFormat_setInt32(f, AMEDIAFORMAT_KEY_MAX_INPUT_SIZE, 32768);
	media_status_t r = AMediaCodec_configure(c, f, NULL, NULL, AMEDIACODEC_CONFIGURE_FLAG_ENCODE);
	AMediaFormat_delete(f);
	if(r != AMEDIA_OK || AMediaCodec_start(c) != AMEDIA_OK)
	{
		CHIAKI_LOGE(rec->log, "Recorder: AAC encoder setup failed: %d, video only", (int)r);
		AMediaCodec_delete(c);
		return NULL;
	}
	CHIAKI_LOGI(rec->log, "Recorder: AAC encoder ready (%u ch, %u Hz)", channels, rate);
	return c;
}

// One encoded AAC frame (t_us = monotonic time of its first sample). Takes the recorder lock briefly.
static void aac_out(KzRecorder *rec, const uint8_t *data, size_t size, int64_t t_us)
{
	chiaki_mutex_lock(&rec->mutex);
	if(rec->replay_on)
		replay_push_at_locked(rec, false, false, data, size, t_us);
	if(rec->started && rec->audio_track >= 0)
	{
		int64_t pts = t_us - rec->t0_us;
		if(pts >= 0) // skip audio from before the recording started
		{
			if(pts <= rec->last_audio_us)
				pts = rec->last_audio_us + 1;
			rec->last_audio_us = pts;
			AMediaCodecBufferInfo info = { .offset = 0, .size = (int32_t)size, .presentationTimeUs = pts, .flags = 0 };
			AMediaMuxer_writeSampleData(rec->muxer, (size_t)rec->audio_track, data, &info);
		}
	}
	chiaki_mutex_unlock(&rec->mutex);
}

static void aac_drain(KzRecorder *rec, AMediaCodec *c)
{
	for(;;)
	{
		AMediaCodecBufferInfo info;
		ssize_t idx = AMediaCodec_dequeueOutputBuffer(c, &info, 0);
		if(idx >= 0)
		{
			size_t cap = 0;
			uint8_t *buf = AMediaCodec_getOutputBuffer(c, (size_t)idx, &cap);
			if(buf && info.size > 0 && !(info.flags & AMEDIACODEC_BUFFER_FLAG_CODEC_CONFIG))
				aac_out(rec, buf + info.offset, (size_t)info.size, info.presentationTimeUs);
			AMediaCodec_releaseOutputBuffer(c, (size_t)idx, false);
		}
		else if(idx == AMEDIACODEC_INFO_OUTPUT_FORMAT_CHANGED || idx == AMEDIACODEC_INFO_OUTPUT_BUFFERS_CHANGED)
			continue;
		else
			break;
	}
}

static void *aac_thread_func(void *user)
{
	KzRecorder *rec = user;
	AMediaCodec *c = NULL;
	bool failed = false;
	uint32_t channels = 0, rate = 0;
	uint8_t *chunk = malloc(KZ_PCM_CAP);
	if(!chunk)
		return NULL;
	for(;;)
	{
		chiaki_mutex_lock(&rec->pcm_mutex);
		while(!rec->aac_quit && rec->pcm_len == 0)
			chiaki_cond_timedwait(&rec->pcm_cond, &rec->pcm_mutex, 200);
		if(rec->aac_quit)
		{
			chiaki_mutex_unlock(&rec->pcm_mutex);
			break;
		}
		size_t n = rec->pcm_len;
		int64_t t = rec->pcm_t_us;
		memcpy(chunk, rec->pcm_buf, n);
		rec->pcm_len = 0;
		chiaki_mutex_unlock(&rec->pcm_mutex);

		chiaki_mutex_lock(&rec->mutex);
		channels = rec->audio_channels;
		rate = rec->audio_rate;
		chiaki_mutex_unlock(&rec->mutex);
		if(!c && !failed && channels && rate)
		{
			c = aac_open(rec, channels, rate);
			failed = !c;
			chiaki_mutex_lock(&rec->mutex);
			rec->aac_ready = c != NULL;
			chiaki_mutex_unlock(&rec->mutex);
		}
		if(!c)
			continue;

		const size_t frame_bytes = sizeof(int16_t) * channels;
		const uint8_t *src = chunk;
		while(n > 0)
		{
			ssize_t idx = AMediaCodec_dequeueInputBuffer(c, 10000);
			if(idx < 0)
			{
				aac_drain(rec, c);
				if(rec->aac_quit)
					break;
				continue;
			}
			size_t cap = 0;
			uint8_t *in = AMediaCodec_getInputBuffer(c, (size_t)idx, &cap);
			size_t m = n < cap ? n : cap;
			m -= m % frame_bytes;
			if(!in || m == 0)
			{
				AMediaCodec_queueInputBuffer(c, (size_t)idx, 0, 0, (uint64_t)t, 0);
				break;
			}
			memcpy(in, src, m);
			AMediaCodec_queueInputBuffer(c, (size_t)idx, 0, m, (uint64_t)t, 0);
			t += (int64_t)(m / frame_bytes) * 1000000 / (int64_t)rate;
			src += m;
			n -= m;
		}
		aac_drain(rec, c);
	}
	if(c)
	{
		AMediaCodec_stop(c);
		AMediaCodec_delete(c);
	}
	free(chunk);
	return NULL;
}

void kz_recorder_pcm(KzRecorder *rec, const int16_t *buf, size_t samples)
{
	// Called on the audio decoder's thread: only copy, never touch the encoder or the recorder lock.
	if(samples == 0 || !rec->aac_thread_ok || !(atomic_load(&rec->audio_wanted)))
		return;
	size_t bytes = samples * sizeof(int16_t);
	chiaki_mutex_lock(&rec->pcm_mutex);
	if(rec->pcm_len == 0)
		rec->pcm_t_us = now_us();
	if(rec->pcm_len + bytes <= KZ_PCM_CAP)
	{
		memcpy(rec->pcm_buf + rec->pcm_len, buf, bytes);
		rec->pcm_len += bytes;
	}
	chiaki_mutex_unlock(&rec->pcm_mutex);
	chiaki_cond_signal(&rec->pcm_cond);
}

// ---------------------------------------------------------------- replay API

void kz_recorder_replay_enable(KzRecorder *rec, bool on)
{
	chiaki_mutex_lock(&rec->mutex);
	rec->replay_on = on;
	atomic_store(&rec->audio_wanted, on || rec->muxer != NULL);
	rec->replay_idr_req_us = 0;
	if(!on)
		replay_clear_locked(rec);
	chiaki_mutex_unlock(&rec->mutex);
}

bool kz_recorder_replay_wants_idr(KzRecorder *rec)
{
	chiaki_mutex_lock(&rec->mutex);
	bool want = false;
	if(rec->replay_on)
	{
		int64_t now = now_us();
		if(rec->replay_idr_req_us == 0 || now - rec->replay_idr_req_us >= REPLAY_IDR_EVERY_US)
		{
			rec->replay_idr_req_us = now;
			want = true;
		}
	}
	chiaki_mutex_unlock(&rec->mutex);
	return want;
}

uint64_t kz_recorder_replay_save(KzRecorder *rec, int fd)
{
	uint64_t frames = 0;
	AMediaMuxer *muxer = NULL;
	ssize_t vt = -1, at = -1;
	ReplaySample *list = NULL;

	// Under the lock: trim, take the whole queue out (the stream keeps filling a fresh one) and set up tracks.
	chiaki_mutex_lock(&rec->mutex);
	if(rec->replay_head && rec->param_sets)
	{
		replay_trim_locked(rec, rec->replay_tail->t_us);
		muxer = AMediaMuxer_new(fd, AMEDIAMUXER_OUTPUT_FORMAT_MPEG_4);
		if(muxer && add_tracks_locked(rec, muxer, &vt, &at))
		{
			list = rec->replay_head;
			rec->replay_head = rec->replay_tail = NULL;
			rec->replay_bytes = 0;
			rec->replay_idr_req_us = 0; // ask for a keyframe right away so the new buffer starts soon
		}
	}
	chiaki_mutex_unlock(&rec->mutex);

	// Without the lock: mux (tens of MB) so the live stream never waits on the file.
	if(list && AMediaMuxer_start(muxer) == AMEDIA_OK)
	{
		int64_t t0 = list->t_us, last_v = -1, last_a = -1;
		for(ReplaySample *s = list; s; s = s->next)
		{
			int64_t pts = s->t_us - t0;
			if(s->video)
			{
				if(pts <= last_v) pts = last_v + 1;
				last_v = pts;
				AMediaCodecBufferInfo info = { .offset = 0, .size = (int32_t)s->size, .presentationTimeUs = pts, .flags = s->key ? KZ_REC_FLAG_KEY_FRAME : 0 };
				if(AMediaMuxer_writeSampleData(muxer, (size_t)vt, s->data, &info) == AMEDIA_OK)
					frames++;
			}
			else if(at >= 0 && pts >= 0)
			{
				if(pts <= last_a) pts = last_a + 1;
				last_a = pts;
				AMediaCodecBufferInfo info = { .offset = 0, .size = (int32_t)s->size, .presentationTimeUs = pts, .flags = 0 };
				AMediaMuxer_writeSampleData(muxer, (size_t)at, s->data, &info);
			}
		}
		if(AMediaMuxer_stop(muxer) != AMEDIA_OK)
			frames = 0;
		CHIAKI_LOGI(rec->log, "Recorder: replay saved, %llu frames", (unsigned long long)frames);
	}
	else
		CHIAKI_LOGE(rec->log, "Recorder: replay save failed (buffer empty or muxer setup)");
	while(list)
	{
		ReplaySample *n = list->next;
		free(list);
		list = n;
	}
	if(muxer)
		AMediaMuxer_delete(muxer);
	close(fd);
	return frames;
}
