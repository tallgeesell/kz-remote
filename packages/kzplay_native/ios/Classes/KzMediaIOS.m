// SPDX-License-Identifier: AGPL-3.0-only
// KZ Play iOS media backend — see KzMediaIOS.h.

#import "KzMediaIOS.h"

#import <AudioToolbox/AudioToolbox.h>
#import <CoreMedia/CoreMedia.h>
#import <VideoToolbox/VideoToolbox.h>
#import <os/lock.h>
#import <os/log.h>

#include <chiaki/session.h>
#include <chiaki/audioreceiver.h>

#include <stdatomic.h>
#include <string.h>

// ---------------------------------------------------------------- log

static void kz_log_cb(ChiakiLogLevel level, const char *msg, void *user)
{
	static os_log_t logger;
	static dispatch_once_t once;
	dispatch_once(&once, ^{ logger = os_log_create("com.tataku.kzplay", "chiaki"); });
	os_log_type_t t = level == CHIAKI_LOG_ERROR ? OS_LOG_TYPE_ERROR : OS_LOG_TYPE_DEFAULT;
	os_log_with_type(logger, t, "%{public}s", msg);
}

void kz_platform_log_init(ChiakiLog *log)
{
	chiaki_log_init(log, CHIAKI_LOG_ALL & ~CHIAKI_LOG_VERBOSE, kz_log_cb, NULL);
}

void kz_platform_log_fini(ChiakiLog *log)
{
	(void)log;
}

// ---------------------------------------------------------------- media state

#define KZ_AUDIO_RING_BYTES (48000 * 2 * 2) // 1 s of 48 kHz stereo s16
#define KZ_AUDIO_QUEUE_BUFFERS 3

struct kz_media_t
{
	ChiakiLog *log;
	bool hevc;

	// video
	VTDecompressionSessionRef vt;
	CMVideoFormatDescriptionRef fmt;
	NSData *vps, *sps, *pps;
	os_unfair_lock frame_lock;
	CVPixelBufferRef frame;
	KzFrameAvailable frame_cb;

	// audio
	AudioConverterRef converter;
	AudioQueueRef queue;
	AudioStreamBasicDescription pcm_format;
	uint32_t frame_size; // samples per channel per Opus packet
	uint8_t *ring;
	size_t ring_read, ring_fill;
	os_unfair_lock ring_lock;
	atomic_bool muted;
	const uint8_t *pending_packet; // AudioConverter input
	UInt32 pending_size;
	AudioStreamPacketDescription pending_desc;
};

// ---------------------------------------------------------------- video

static void vt_output_cb(void *ref, void *src, OSStatus status, VTDecodeInfoFlags flags,
		CVImageBufferRef image, CMTime pts, CMTime dur)
{
	KzMedia *m = ref;
	if(status != noErr || !image)
		return;
	CVPixelBufferRetain(image);
	os_unfair_lock_lock(&m->frame_lock);
	CVPixelBufferRef old = m->frame;
	m->frame = image;
	KzFrameAvailable cb = m->frame_cb;
	os_unfair_lock_unlock(&m->frame_lock);
	if(old)
		CVPixelBufferRelease(old);
	if(cb)
		cb();
}

static void vt_teardown(KzMedia *m)
{
	if(m->vt)
	{
		VTDecompressionSessionWaitForAsynchronousFrames(m->vt);
		VTDecompressionSessionInvalidate(m->vt);
		CFRelease(m->vt);
		m->vt = NULL;
	}
	if(m->fmt)
	{
		CFRelease(m->fmt);
		m->fmt = NULL;
	}
}

static bool vt_setup(KzMedia *m)
{
	vt_teardown(m);
	OSStatus st;
	if(m->hevc)
	{
		if(!m->vps || !m->sps || !m->pps)
			return false;
		const uint8_t *sets[3] = { m->vps.bytes, m->sps.bytes, m->pps.bytes };
		size_t sizes[3] = { m->vps.length, m->sps.length, m->pps.length };
		st = CMVideoFormatDescriptionCreateFromHEVCParameterSets(kCFAllocatorDefault, 3, sets, sizes, 4, NULL, &m->fmt);
	}
	else
	{
		if(!m->sps || !m->pps)
			return false;
		const uint8_t *sets[2] = { m->sps.bytes, m->pps.bytes };
		size_t sizes[2] = { m->sps.length, m->pps.length };
		st = CMVideoFormatDescriptionCreateFromH264ParameterSets(kCFAllocatorDefault, 2, sets, sizes, 4, &m->fmt);
	}
	if(st != noErr)
	{
		CHIAKI_LOGE(m->log, "KZ iOS: format description failed: %d", (int)st);
		return false;
	}
	NSDictionary *attrs = @{
		(id)kCVPixelBufferPixelFormatTypeKey: @(kCVPixelFormatType_32BGRA),
		(id)kCVPixelBufferIOSurfacePropertiesKey: @{},
		(id)kCVPixelBufferMetalCompatibilityKey: @YES,
	};
	VTDecompressionOutputCallbackRecord cb = { vt_output_cb, m };
	st = VTDecompressionSessionCreate(kCFAllocatorDefault, m->fmt, NULL, (__bridge CFDictionaryRef)attrs, &cb, &m->vt);
	if(st != noErr)
	{
		CHIAKI_LOGE(m->log, "KZ iOS: VTDecompressionSessionCreate failed: %d", (int)st);
		vt_teardown(m);
		return false;
	}
	VTSessionSetProperty(m->vt, kVTDecompressionPropertyKey_RealTime, kCFBooleanTrue);
	CHIAKI_LOGI(m->log, "KZ iOS: VideoToolbox %s decoder ready", m->hevc ? "HEVC" : "H.264");
	return true;
}

// Calls cb for every NAL unit (without start code) in an Annex-B buffer.
static void for_each_nal(const uint8_t *buf, size_t size, void (^cb)(const uint8_t *nal, size_t len))
{
	size_t i = 0, start = SIZE_MAX;
	while(i + 3 <= size)
	{
		bool sc3 = buf[i] == 0 && buf[i + 1] == 0 && buf[i + 2] == 1;
		if(sc3)
		{
			if(start != SIZE_MAX)
			{
				size_t end = i;
				while(end > start && buf[end - 1] == 0) // trailing zero of a 4-byte start code
					end--;
				if(end > start)
					cb(buf + start, end - start);
			}
			i += 3;
			start = i;
			continue;
		}
		i++;
	}
	if(start != SIZE_MAX && start < size)
		cb(buf + start, size - start);
}

static bool video_sample_cb(uint8_t *buf, size_t buf_size, int32_t frames_lost, bool frame_recovered, void *user)
{
	KzMedia *m = user;
	NSMutableData *avcc = [NSMutableData dataWithCapacity:buf_size + 16];
	__block bool params_changed = false;
	for_each_nal(buf, buf_size, ^(const uint8_t *nal, size_t len) {
		NSData *d = nil;
		if(m->hevc)
		{
			int type = (nal[0] >> 1) & 0x3f;
			if(type == 32) { d = [NSData dataWithBytes:nal length:len]; if(![d isEqual:m->vps]) { m->vps = d; params_changed = true; } return; }
			if(type == 33) { d = [NSData dataWithBytes:nal length:len]; if(![d isEqual:m->sps]) { m->sps = d; params_changed = true; } return; }
			if(type == 34) { d = [NSData dataWithBytes:nal length:len]; if(![d isEqual:m->pps]) { m->pps = d; params_changed = true; } return; }
		}
		else
		{
			int type = nal[0] & 0x1f;
			if(type == 7) { d = [NSData dataWithBytes:nal length:len]; if(![d isEqual:m->sps]) { m->sps = d; params_changed = true; } return; }
			if(type == 8) { d = [NSData dataWithBytes:nal length:len]; if(![d isEqual:m->pps]) { m->pps = d; params_changed = true; } return; }
		}
		uint32_t be = CFSwapInt32HostToBig((uint32_t)len);
		[avcc appendBytes:&be length:4];
		[avcc appendBytes:nal length:len];
	});

	if(params_changed || !m->vt)
	{
		if(!vt_setup(m))
			return false; // no decoder yet: ask for an IDR
	}
	if(avcc.length == 0)
		return true;

	CMBlockBufferRef block = NULL;
	void *mem = malloc(avcc.length);
	if(!mem)
		return false;
	memcpy(mem, avcc.bytes, avcc.length);
	OSStatus st = CMBlockBufferCreateWithMemoryBlock(kCFAllocatorDefault, mem, avcc.length, kCFAllocatorMalloc,
			NULL, 0, avcc.length, 0, &block);
	if(st != noErr)
	{
		free(mem);
		return false;
	}
	CMSampleBufferRef sample = NULL;
	size_t sample_size = avcc.length;
	st = CMSampleBufferCreateReady(kCFAllocatorDefault, block, m->fmt, 1, 0, NULL, 1, &sample_size, &sample);
	CFRelease(block);
	if(st != noErr)
		return false;
	CFArrayRef atts = CMSampleBufferGetSampleAttachmentsArray(sample, true);
	if(atts && CFArrayGetCount(atts) > 0)
	{
		CFMutableDictionaryRef a = (CFMutableDictionaryRef)CFArrayGetValueAtIndex(atts, 0);
		CFDictionarySetValue(a, kCMSampleAttachmentKey_DisplayImmediately, kCFBooleanTrue);
	}
	VTDecodeInfoFlags info = 0;
	st = VTDecompressionSessionDecodeFrame(m->vt, sample, 0, NULL, &info);
	CFRelease(sample);
	if(st == kVTInvalidSessionErr)
	{
		// e.g. app returned from background: rebuild on next parameter sets / frame
		vt_teardown(m);
		return false;
	}
	return st == noErr;
}

CVPixelBufferRef kz_media_ios_copy_frame(KzMedia *m)
{
	if(!m)
		return NULL;
	os_unfair_lock_lock(&m->frame_lock);
	CVPixelBufferRef f = m->frame;
	if(f)
		CVPixelBufferRetain(f);
	os_unfair_lock_unlock(&m->frame_lock);
	return f;
}

void kz_media_ios_set_frame_callback(KzMedia *m, KzFrameAvailable cb)
{
	if(!m)
		return;
	os_unfair_lock_lock(&m->frame_lock);
	m->frame_cb = [cb copy];
	os_unfair_lock_unlock(&m->frame_lock);
}

// ---------------------------------------------------------------- audio

static void ring_push(KzMedia *m, const uint8_t *data, size_t len)
{
	os_unfair_lock_lock(&m->ring_lock);
	if(len > KZ_AUDIO_RING_BYTES)
	{
		data += len - KZ_AUDIO_RING_BYTES;
		len = KZ_AUDIO_RING_BYTES;
	}
	size_t free_space = KZ_AUDIO_RING_BYTES - m->ring_fill;
	if(len > free_space) // overflow: drop oldest (keeps latency bounded)
	{
		size_t drop = len - free_space;
		m->ring_read = (m->ring_read + drop) % KZ_AUDIO_RING_BYTES;
		m->ring_fill -= drop;
	}
	size_t w = (m->ring_read + m->ring_fill) % KZ_AUDIO_RING_BYTES;
	for(size_t done = 0; done < len;)
	{
		size_t chunk = MIN(len - done, KZ_AUDIO_RING_BYTES - w);
		memcpy(m->ring + w, data + done, chunk);
		w = (w + chunk) % KZ_AUDIO_RING_BYTES;
		done += chunk;
	}
	m->ring_fill += len;
	os_unfair_lock_unlock(&m->ring_lock);
}

static size_t ring_pop(KzMedia *m, uint8_t *out, size_t len)
{
	os_unfair_lock_lock(&m->ring_lock);
	size_t n = MIN(len, m->ring_fill);
	for(size_t done = 0; done < n;)
	{
		size_t chunk = MIN(n - done, KZ_AUDIO_RING_BYTES - m->ring_read);
		memcpy(out + done, m->ring + m->ring_read, chunk);
		m->ring_read = (m->ring_read + chunk) % KZ_AUDIO_RING_BYTES;
		done += chunk;
	}
	m->ring_fill -= n;
	os_unfair_lock_unlock(&m->ring_lock);
	return n;
}

static void aq_output_cb(void *user, AudioQueueRef q, AudioQueueBufferRef b)
{
	KzMedia *m = user;
	size_t got = ring_pop(m, b->mAudioData, b->mAudioDataBytesCapacity);
	if(got < b->mAudioDataBytesCapacity)
		memset((uint8_t *)b->mAudioData + got, 0, b->mAudioDataBytesCapacity - got);
	b->mAudioDataByteSize = b->mAudioDataBytesCapacity;
	AudioQueueEnqueueBuffer(q, b, 0, NULL);
}

static void audio_teardown(KzMedia *m)
{
	if(m->queue)
	{
		AudioQueueStop(m->queue, true);
		AudioQueueDispose(m->queue, true);
		m->queue = NULL;
	}
	if(m->converter)
	{
		AudioConverterDispose(m->converter);
		m->converter = NULL;
	}
}

static void audio_header_cb(ChiakiAudioHeader *header, void *user)
{
	KzMedia *m = user;
	audio_teardown(m);
	m->frame_size = header->frame_size;

	AudioStreamBasicDescription in = { 0 };
	in.mSampleRate = header->rate;
	in.mFormatID = kAudioFormatOpus;
	in.mChannelsPerFrame = header->channels;
	in.mFramesPerPacket = header->frame_size;

	AudioStreamBasicDescription out = { 0 };
	out.mSampleRate = header->rate;
	out.mFormatID = kAudioFormatLinearPCM;
	out.mFormatFlags = kLinearPCMFormatFlagIsSignedInteger | kLinearPCMFormatFlagIsPacked;
	out.mChannelsPerFrame = header->channels;
	out.mBitsPerChannel = 16;
	out.mBytesPerFrame = 2 * header->channels;
	out.mFramesPerPacket = 1;
	out.mBytesPerPacket = out.mBytesPerFrame;
	m->pcm_format = out;

	OSStatus st = AudioConverterNew(&in, &out, &m->converter);
	if(st != noErr)
	{
		CHIAKI_LOGE(m->log, "KZ iOS: Opus AudioConverter failed: %d", (int)st);
		return;
	}
	st = AudioQueueNewOutput(&out, aq_output_cb, m, NULL, kCFRunLoopCommonModes, 0, &m->queue);
	if(st != noErr)
	{
		CHIAKI_LOGE(m->log, "KZ iOS: AudioQueueNewOutput failed: %d", (int)st);
		return;
	}
	UInt32 bytes = header->frame_size * out.mBytesPerFrame; // one Opus packet (10 ms) per buffer
	for(int i = 0; i < KZ_AUDIO_QUEUE_BUFFERS; i++)
	{
		AudioQueueBufferRef b;
		if(AudioQueueAllocateBuffer(m->queue, bytes, &b) == noErr)
		{
			memset(b->mAudioData, 0, bytes);
			b->mAudioDataByteSize = bytes;
			AudioQueueEnqueueBuffer(m->queue, b, 0, NULL);
		}
	}
	AudioQueueStart(m->queue, NULL);
	CHIAKI_LOGI(m->log, "KZ iOS: audio %u Hz, %u ch, %u frames/packet", header->rate, header->channels, header->frame_size);
}

static OSStatus converter_input(AudioConverterRef c, UInt32 *packets, AudioBufferList *data,
		AudioStreamPacketDescription **desc, void *user)
{
	KzMedia *m = user;
	if(!m->pending_packet)
	{
		*packets = 0;
		return 1; // no more input for this call
	}
	data->mNumberBuffers = 1;
	data->mBuffers[0].mData = (void *)m->pending_packet;
	data->mBuffers[0].mDataByteSize = m->pending_size;
	data->mBuffers[0].mNumberChannels = m->pcm_format.mChannelsPerFrame;
	m->pending_desc.mStartOffset = 0;
	m->pending_desc.mVariableFramesInPacket = 0;
	m->pending_desc.mDataByteSize = m->pending_size;
	if(desc)
		*desc = &m->pending_desc;
	*packets = 1;
	m->pending_packet = NULL;
	return noErr;
}

static void audio_frame_cb(uint8_t *buf, size_t buf_size, void *user)
{
	KzMedia *m = user;
	if(!m->converter || !m->frame_size)
		return;
	UInt32 out_bytes = m->frame_size * m->pcm_format.mBytesPerFrame;
	uint8_t pcm[out_bytes];
	AudioBufferList list;
	list.mNumberBuffers = 1;
	list.mBuffers[0].mNumberChannels = m->pcm_format.mChannelsPerFrame;
	list.mBuffers[0].mDataByteSize = out_bytes;
	list.mBuffers[0].mData = pcm;
	UInt32 out_packets = m->frame_size;
	m->pending_packet = buf;
	m->pending_size = (UInt32)buf_size;
	OSStatus st = AudioConverterFillComplexBuffer(m->converter, converter_input, m, &out_packets, &list, NULL);
	m->pending_packet = NULL;
	if(st != noErr && st != 1)
		return;
	size_t got = list.mBuffers[0].mDataByteSize;
	if(atomic_load(&m->muted))
		memset(pcm, 0, got);
	ring_push(m, pcm, got);
}

// ---------------------------------------------------------------- kz_media API

KzMedia *kz_media_new(ChiakiLog *log, const ChiakiConnectInfo *ci, ChiakiErrorCode *err)
{
	KzMedia *m = calloc(1, sizeof(KzMedia));
	if(!m)
	{
		*err = CHIAKI_ERR_MEMORY;
		return NULL;
	}
	m->ring = calloc(1, KZ_AUDIO_RING_BYTES);
	if(!m->ring)
	{
		free(m);
		*err = CHIAKI_ERR_MEMORY;
		return NULL;
	}
	m->log = log;
	m->hevc = ci->ps5 && chiaki_codec_is_h265(ci->video_profile.codec);
	m->frame_lock = OS_UNFAIR_LOCK_INIT;
	m->ring_lock = OS_UNFAIR_LOCK_INIT;
	atomic_init(&m->muted, false);
	*err = CHIAKI_ERR_SUCCESS;
	return m;
}

void kz_media_attach(KzMedia *m, ChiakiSession *session)
{
	chiaki_session_set_video_sample_cb(session, video_sample_cb, m);
	ChiakiAudioSink sink = { 0 };
	sink.user = m;
	sink.header_cb = audio_header_cb;
	sink.frame_cb = audio_frame_cb;
	chiaki_session_set_audio_sink(session, &sink);
}

void kz_media_set_muted(KzMedia *m, bool muted)
{
	if(m)
		atomic_store(&m->muted, muted);
}

void kz_media_free(KzMedia *m)
{
	if(!m)
		return;
	audio_teardown(m);
	vt_teardown(m);
	kz_media_ios_set_frame_callback(m, nil);
	if(m->frame)
		CVPixelBufferRelease(m->frame);
	m->vps = m->sps = m->pps = nil;
	free(m->ring);
	free(m);
}
