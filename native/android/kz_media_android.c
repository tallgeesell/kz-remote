// SPDX-License-Identifier: AGPL-3.0-only
// KZ Play — Android media backend: chiaki-ng's NDK MediaCodec video/audio decoders + Oboe output.
// The video Surface comes from a Flutter SurfaceProducer via JNI (KzNative.setSurface).

#include <jni.h>

#include "../src/kz_media.h"
#include "../src/kz_bridge.h"

#include "chiaki-jni.h"
#include "log.h"
#include "video-decoder.h"
#include "audio-decoder.h"
#include "audio-output.h"
#include "kz_recorder.h"

#include <stdatomic.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

// ---------------------------------------------------------------- JNI globals needed by chiaki's log.c

JavaVM *global_vm;

JNIEnv *attach_thread_jni()
{
	JNIEnv *env;
	int r = (*global_vm)->GetEnv(global_vm, (void **)&env, JNI_VERSION);
	if(r == JNI_OK)
		return env;
	if((*global_vm)->AttachCurrentThread(global_vm, &env, NULL) == 0)
		return env;
	return NULL;
}

jobject jnistr_from_ascii(JNIEnv *env, const char *str)
{
	if(!str)
		return NULL;
	size_t len = strlen(str);
	jbyteArray array = E->NewByteArray(env, (jsize)len);
	E->SetByteArrayRegion(env, array, 0, (jsize)len, (const jbyte *)str);
	jstring charset = E->NewStringUTF(env, "US-ASCII");
	jclass string_class = E->FindClass(env, "java/lang/String");
	jmethodID ctor = E->GetMethodID(env, string_class, "<init>", "([BLjava/lang/String;)V");
	jobject r = E->NewObject(env, string_class, ctor, array, charset);
	E->DeleteLocalRef(env, array);
	E->DeleteLocalRef(env, charset);
	return r;
}

JNIEXPORT jint JNI_OnLoad(JavaVM *vm, void *reserved)
{
	global_vm = vm;
	return JNI_VERSION;
}

// ---------------------------------------------------------------- log

void kz_platform_log_init(ChiakiLog *log)
{
	android_chiaki_file_log_init(log, CHIAKI_LOG_ALL & ~CHIAKI_LOG_VERBOSE, NULL);
}

void kz_platform_log_fini(ChiakiLog *log)
{
	android_chiaki_file_log_fini(log);
}

// ---------------------------------------------------------------- media

struct kz_media_t
{
	AndroidChiakiVideoDecoder video;
	AndroidChiakiAudioDecoder audio;
	void *audio_output;
	atomic_bool muted;
	int16_t *silence; // zero buffer pushed instead of decoded audio while muted
	size_t silence_samples;
	KzRecorder recorder;
	ChiakiSession *session;
	ChiakiAudioSink decoder_sink; // the decoder's own sink; ours taps the packets for the recorder first
};

static bool video_sample_cb(uint8_t *buf, size_t buf_size, int32_t frames_lost, bool frame_recovered, void *user)
{
	KzMedia *m = user;
	kz_recorder_video(&m->recorder, buf, buf_size);
	if(m->session && kz_recorder_replay_wants_idr(&m->recorder))
		chiaki_session_request_idr(m->session); // replay buffer can only be cut at keyframes
	return android_chiaki_video_decoder_video_sample(buf, buf_size, frames_lost, frame_recovered, &m->video);
}

static void audio_header_tap(ChiakiAudioHeader *header, void *user)
{
	KzMedia *m = user;
	kz_recorder_audio_header(&m->recorder, header->channels, header->rate);
	m->decoder_sink.header_cb(header, m->decoder_sink.user);
}

static void audio_frame_tap(uint8_t *buf, size_t buf_size, void *user)
{
	KzMedia *m = user;
	m->decoder_sink.frame_cb(buf, buf_size, m->decoder_sink.user);
}

static void audio_settings_cb(uint32_t channels, uint32_t rate, void *user)
{
	KzMedia *m = user;
	android_chiaki_audio_output_settings(channels, rate, m->audio_output);
}

static void audio_frame_cb(int16_t *buf, size_t samples_count, void *user)
{
	KzMedia *m = user;
	kz_recorder_pcm(&m->recorder, buf, samples_count); // recordings keep the sound even when muted
	if(atomic_load(&m->muted))
	{
		// buf is MediaCodec's output buffer and is mapped read-only: never write to it.
		if(m->silence_samples < samples_count)
		{
			int16_t *nb = realloc(m->silence, samples_count * sizeof(int16_t));
			if(!nb)
				return;
			memset(nb, 0, samples_count * sizeof(int16_t));
			m->silence = nb;
			m->silence_samples = samples_count;
		}
		buf = m->silence;
	}
	android_chiaki_audio_output_frame(buf, samples_count, m->audio_output);
}

KzMedia *kz_media_new(ChiakiLog *log, const ChiakiConnectInfo *ci, ChiakiErrorCode *err)
{
	KzMedia *m = calloc(1, sizeof(KzMedia));
	if(!m)
	{
		*err = CHIAKI_ERR_MEMORY;
		return NULL;
	}
	atomic_init(&m->muted, false);
	*err = android_chiaki_video_decoder_init(&m->video, log,
			(int32_t)ci->video_profile.width, (int32_t)ci->video_profile.height,
			ci->ps5 ? ci->video_profile.codec : CHIAKI_CODEC_H264);
	if(*err != CHIAKI_ERR_SUCCESS)
	{
		free(m);
		return NULL;
	}
	*err = android_chiaki_audio_decoder_init(&m->audio, log);
	if(*err != CHIAKI_ERR_SUCCESS)
	{
		android_chiaki_video_decoder_fini(&m->video);
		free(m);
		return NULL;
	}
	bool hevc = ci->ps5 && chiaki_codec_is_h265(ci->video_profile.codec);
	if(kz_recorder_init(&m->recorder, log, hevc, (int32_t)ci->video_profile.width, (int32_t)ci->video_profile.height) != CHIAKI_ERR_SUCCESS)
	{
		android_chiaki_audio_decoder_fini(&m->audio);
		android_chiaki_video_decoder_fini(&m->video);
		free(m);
		*err = CHIAKI_ERR_UNKNOWN;
		return NULL;
	}
	m->audio_output = android_chiaki_audio_output_new(log);
	android_chiaki_audio_decoder_set_cb(&m->audio, audio_settings_cb, audio_frame_cb, m);
	return m;
}

void kz_media_attach(KzMedia *m, ChiakiSession *session)
{
	m->session = session;
	chiaki_session_set_video_sample_cb(session, video_sample_cb, m);
	android_chiaki_audio_decoder_get_sink(&m->audio, &m->decoder_sink);
	ChiakiAudioSink sink = { .user = m, .header_cb = audio_header_tap, .frame_cb = audio_frame_tap };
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
	// Decoders first: the audio decoder's thread feeds the recorder (kz_recorder_pcm) until it is gone.
	android_chiaki_video_decoder_fini(&m->video);
	android_chiaki_audio_decoder_fini(&m->audio);
	kz_recorder_fini(&m->recorder); // finishes an unstopped recording so the file stays playable
	android_chiaki_audio_output_free(m->audio_output);
	free(m->silence);
	free(m);
}

// ---------------------------------------------------------------- JNI: com.tataku.kzplay.KzNative

JNIEXPORT void JNICALL Java_com_tataku_kzplay_KzNative_setSurface(JNIEnv *env, jclass clazz, jlong session_ptr, jobject surface)
{
	KzMedia *m = kz_session_get_media((void *)(intptr_t)session_ptr);
	if(!m)
		return;
	android_chiaki_video_decoder_set_surface(&m->video, env, surface);
}

// fd: seekable read/write file descriptor (ownership passes to the recorder)
JNIEXPORT jboolean JNICALL Java_com_tataku_kzplay_KzNative_recordStart(JNIEnv *env, jclass clazz, jlong session_ptr, jint fd)
{
	KzMedia *m = kz_session_get_media((void *)(intptr_t)session_ptr);
	if(!m)
	{
		close(fd);
		return JNI_FALSE;
	}
	if(!kz_recorder_start(&m->recorder, fd))
		return JNI_FALSE;
	if(m->session)
		chiaki_session_request_idr(m->session); // the console only sends keyframes on demand
	return JNI_TRUE;
}

// Returns the number of video frames written; 0 means the file is empty and should be discarded.
JNIEXPORT jlong JNICALL Java_com_tataku_kzplay_KzNative_recordStop(JNIEnv *env, jclass clazz, jlong session_ptr)
{
	KzMedia *m = kz_session_get_media((void *)(intptr_t)session_ptr);
	return m ? (jlong)kz_recorder_stop(&m->recorder) : 0;
}

// "방금 30초 저장" buffer on/off.
JNIEXPORT void JNICALL Java_com_tataku_kzplay_KzNative_replayEnable(JNIEnv *env, jclass clazz, jlong session_ptr, jboolean on)
{
	KzMedia *m = kz_session_get_media((void *)(intptr_t)session_ptr);
	if(m)
		kz_recorder_replay_enable(&m->recorder, on == JNI_TRUE);
}

// Writes the buffered last ~30 s to fd (ownership passes). Returns video frames written (0 = nothing).
// Blocking (muxes tens of MB): call off the UI thread.
JNIEXPORT jlong JNICALL Java_com_tataku_kzplay_KzNative_replaySave(JNIEnv *env, jclass clazz, jlong session_ptr, jint fd)
{
	KzMedia *m = kz_session_get_media((void *)(intptr_t)session_ptr);
	if(!m)
	{
		close(fd);
		return 0;
	}
	return (jlong)kz_recorder_replay_save(&m->recorder, fd);
}
