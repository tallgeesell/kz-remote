// SPDX-License-Identifier: AGPL-3.0-only
// KZ Play — stream recorder: writes the console's own H.264/HEVC packets into an MP4 (no video
// re-encode). Audio: Android's MP4 muxer can't take Opus, so the decoded PCM is encoded to AAC.
// Video param sets are cached from the stream; recording starts on a keyframe.

#ifndef KZ_RECORDER_H
#define KZ_RECORDER_H

#include <chiaki/log.h>
#include <chiaki/thread.h>
#include <media/NdkMediaMuxer.h>
#include <media/NdkMediaCodec.h>

#include <stdatomic.h>
#include <stdbool.h>
#include <stdint.h>
#include <stddef.h>

typedef struct kz_recorder_t
{
	ChiakiLog *log;
	ChiakiMutex mutex;
	bool hevc;
	int32_t width, height;

	uint8_t *param_sets; // Annex-B VPS/SPS/PPS seen last in the stream
	size_t param_sets_len;
	uint32_t audio_channels, audio_rate; // 0 until the audio header arrived
	// Audio: decoded PCM is queued here (memcpy only) and a separate thread encodes it to AAC,
	// so neither the stream thread nor the audio thread ever waits on the encoder.
	ChiakiMutex pcm_mutex;
	ChiakiCond pcm_cond;
	uint8_t *pcm_buf;
	size_t pcm_len;
	int64_t pcm_t_us; // time of the first queued sample
	bool aac_quit;
	bool aac_thread_ok;
	ChiakiThread aac_thread;
	bool aac_ready; // encoder running → audio track can be added
	atomic_bool audio_wanted; // a recording or the replay buffer is on

	AMediaMuxer *muxer; // non-NULL while recording
	int fd;
	bool started; // muxer started (first keyframe written)
	ssize_t video_track, audio_track;
	int64_t t0_us, last_video_us, last_audio_us;
	uint64_t frames;

	// "방금 30초 저장": while replay is on, every packet is copied into this queue (oldest first).
	// It always starts at a keyframe; old keyframe groups drop off once a newer keyframe is 30 s old.
	bool replay_on;
	struct kz_replay_sample_t *replay_head, *replay_tail;
	size_t replay_bytes;
	int64_t replay_idr_req_us; // last time we asked the console for a keyframe
} KzRecorder;

ChiakiErrorCode kz_recorder_init(KzRecorder *rec, ChiakiLog *log, bool hevc, int32_t width, int32_t height);
void kz_recorder_fini(KzRecorder *rec);

// stream taps (called for every sample, recording or not)
void kz_recorder_video(KzRecorder *rec, const uint8_t *buf, size_t size);
void kz_recorder_audio_header(KzRecorder *rec, uint32_t channels, uint32_t rate);
// decoded audio (interleaved 16-bit, samples = total values over all channels)
void kz_recorder_pcm(KzRecorder *rec, const int16_t *buf, size_t samples);

// Takes ownership of fd (seekable, read/write). Video frames are written from the next keyframe on.
bool kz_recorder_start(KzRecorder *rec, int fd);
bool kz_recorder_active(KzRecorder *rec);
// Finishes the file and closes fd. Returns the number of video frames written (0 = nothing usable).
uint64_t kz_recorder_stop(KzRecorder *rec);

// Replay buffer. kz_recorder_replay_wants_idr() says when to ask the console for a keyframe
// (it only sends them on demand, and the buffer can only be cut at keyframes).
void kz_recorder_replay_enable(KzRecorder *rec, bool on);
bool kz_recorder_replay_wants_idr(KzRecorder *rec);
// Writes the buffered seconds to fd (closed afterwards). Returns the video frames written (0 = nothing).
uint64_t kz_recorder_replay_save(KzRecorder *rec, int fd);

#endif
