// SPDX-License-Identifier: AGPL-3.0-only
// KZ Play — flat C API over chiaki-ng's lib for dart:ffi. See kz_bridge.h.

#include "kz_bridge.h"
#include "kz_media.h"

#include <chiaki/common.h>
#include <chiaki/discovery.h>
#include <chiaki/discoveryservice.h>
#include <chiaki/regist.h>
#include <chiaki/session.h>
#include <chiaki/controller.h>
#include <chiaki/videoreceiver.h>
#include <chiaki/remote/holepunch.h>

#define CURL_DISABLE_TYPECHECK 1
#include <curl/curl.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef _WIN32
#include <winsock2.h>
#else
#include <arpa/inet.h>
#include <netinet/in.h>
#endif

// ---------------------------------------------------------------- json helper

typedef struct { char *buf; size_t len, cap; } KzStr;

static void ks_reserve(KzStr *s, size_t add)
{
	if(s->len + add + 1 <= s->cap)
		return;
	size_t cap = s->cap ? s->cap : 256;
	while(cap < s->len + add + 1)
		cap *= 2;
	char *nb = realloc(s->buf, cap);
	if(!nb)
		abort();
	s->buf = nb;
	s->cap = cap;
}

static void ks_raw(KzStr *s, const char *str)
{
	size_t n = strlen(str);
	ks_reserve(s, n);
	memcpy(s->buf + s->len, str, n);
	s->len += n;
	s->buf[s->len] = '\0';
}

static void ks_fmt(KzStr *s, const char *fmt, ...)
{
	char tmp[128];
	va_list ap;
	va_start(ap, fmt);
	vsnprintf(tmp, sizeof(tmp), fmt, ap);
	va_end(ap);
	ks_raw(s, tmp);
}

// JSON string literal (or null). Bytes >= 0x80 are passed through as UTF-8.
static void ks_jstr(KzStr *s, const char *str)
{
	if(!str)
	{
		ks_raw(s, "null");
		return;
	}
	ks_raw(s, "\"");
	for(const unsigned char *p = (const unsigned char *)str; *p; p++)
	{
		char c[8];
		switch(*p)
		{
			case '"': ks_raw(s, "\\\""); break;
			case '\\': ks_raw(s, "\\\\"); break;
			case '\n': ks_raw(s, "\\n"); break;
			case '\r': ks_raw(s, "\\r"); break;
			case '\t': ks_raw(s, "\\t"); break;
			default:
				if(*p < 0x20)
				{
					snprintf(c, sizeof(c), "\\u%04x", *p);
					ks_raw(s, c);
				}
				else
				{
					c[0] = (char)*p;
					c[1] = '\0';
					ks_raw(s, c);
				}
		}
	}
	ks_raw(s, "\"");
}

// fixed-size char field that may not be NUL-terminated
static void ks_jstrn(KzStr *s, const char *str, size_t max)
{
	char *tmp = malloc(max + 1);
	if(!tmp)
		abort();
	memcpy(tmp, str, max);
	tmp[max] = '\0';
	ks_jstr(s, tmp);
	free(tmp);
}

static void ks_hex(KzStr *s, const uint8_t *buf, size_t n)
{
	ks_raw(s, "\"");
	for(size_t i = 0; i < n; i++)
		ks_fmt(s, "%02x", buf[i]);
	ks_raw(s, "\"");
}

static void kz_emit(KzJsonCb cb, int64_t tag, KzStr *s)
{
	if(cb)
		cb(tag, s->buf); // ownership moves to the receiver (kz_free)
	else
		free(s->buf);
	s->buf = NULL;
	s->len = s->cap = 0;
}

// ---------------------------------------------------------------- global

static ChiakiLog global_log;
static bool lib_initialized = false;

KZ_EXPORT int kz_init(void)
{
	if(lib_initialized)
		return CHIAKI_ERR_SUCCESS;
	kz_platform_log_init(&global_log);
	ChiakiErrorCode err = chiaki_lib_init();
	CHIAKI_LOGI(&global_log, "KZ Play: chiaki lib init: %s", chiaki_error_string(err));
	if(err == CHIAKI_ERR_SUCCESS)
		lib_initialized = true;
	return err;
}

KZ_EXPORT void kz_free(void *p)
{
	free(p);
}

KZ_EXPORT const char *kz_error_string(int err)
{
	return chiaki_error_string((ChiakiErrorCode)err);
}

// ---------------------------------------------------------------- discovery

typedef struct
{
	ChiakiDiscoveryService service;
	KzJsonCb cb;
	int64_t tag;
} KzDiscovery;

static const char *host_state_str(ChiakiDiscoveryHostState state)
{
	switch(state)
	{
		case CHIAKI_DISCOVERY_HOST_STATE_READY: return "ready";
		case CHIAKI_DISCOVERY_HOST_STATE_STANDBY: return "standby";
		default: return "unknown";
	}
}

static void discovery_cb(ChiakiDiscoveryHost *hosts, size_t hosts_count, void *user)
{
	KzDiscovery *d = user;
	KzStr s = { 0 };
	ks_raw(&s, "{\"hosts\":[");
	for(size_t i = 0; i < hosts_count; i++)
	{
		ChiakiDiscoveryHost *h = &hosts[i];
		if(i)
			ks_raw(&s, ",");
		ks_raw(&s, "{\"state\":"); ks_jstr(&s, host_state_str(h->state));
		ks_fmt(&s, ",\"request_port\":%u", (unsigned)h->host_request_port);
		ks_raw(&s, ",\"addr\":"); ks_jstr(&s, h->host_addr);
		ks_raw(&s, ",\"name\":"); ks_jstr(&s, h->host_name);
		ks_raw(&s, ",\"type\":"); ks_jstr(&s, h->host_type);
		ks_raw(&s, ",\"id\":"); ks_jstr(&s, h->host_id);
		ks_raw(&s, ",\"system_version\":"); ks_jstr(&s, h->system_version);
		ks_raw(&s, ",\"protocol_version\":"); ks_jstr(&s, h->device_discovery_protocol_version);
		ks_raw(&s, ",\"app_name\":"); ks_jstr(&s, h->running_app_name);
		ks_raw(&s, ",\"app_titleid\":"); ks_jstr(&s, h->running_app_titleid);
		ks_raw(&s, "}");
	}
	ks_raw(&s, "]}");
	kz_emit(d->cb, d->tag, &s);
}

KZ_EXPORT void *kz_discovery_start(KzJsonCb cb, int64_t tag, int *err_out)
{
	ChiakiErrorCode err = CHIAKI_ERR_SUCCESS;
	KzDiscovery *d = calloc(1, sizeof(KzDiscovery));
	if(!d)
	{
		err = CHIAKI_ERR_MEMORY;
		goto beach;
	}
	d->cb = cb;
	d->tag = tag;

	struct sockaddr_in addr = { 0 };
	addr.sin_family = AF_INET;
	addr.sin_port = htons(CHIAKI_DISCOVERY_PORT_PS4);
	addr.sin_addr.s_addr = htonl(0xffffffff);
	struct sockaddr_storage send_addr = { 0 };
	memcpy(&send_addr, &addr, sizeof(addr));

	ChiakiDiscoveryServiceOptions options = { 0 };
	options.hosts_max = 16;
	options.host_drop_pings = 3;
	options.ping_ms = 500;
	options.ping_initial_ms = 0;
	options.send_addr = &send_addr;
	options.send_addr_size = sizeof(addr);
	options.cb = discovery_cb;
	options.cb_user = d;

	err = chiaki_discovery_service_init(&d->service, &options, &global_log);
	if(err != CHIAKI_ERR_SUCCESS)
	{
		CHIAKI_LOGE(&global_log, "KZ Play: discovery init failed: %s", chiaki_error_string(err));
		free(d);
		d = NULL;
	}
beach:
	if(err_out)
		*err_out = err;
	return d;
}

KZ_EXPORT void kz_discovery_stop(void *discovery)
{
	KzDiscovery *d = discovery;
	if(!d)
		return;
	chiaki_discovery_service_fini(&d->service);
	free(d);
}

KZ_EXPORT int kz_wakeup(const char *host, const uint8_t *regist_key16, bool ps5)
{
	// rp_regist_key is an ascii hex string, \0 padded; its value is the wakeup credential.
	char key[CHIAKI_SESSION_AUTH_SIZE + 1];
	memcpy(key, regist_key16, CHIAKI_SESSION_AUTH_SIZE);
	key[CHIAKI_SESSION_AUTH_SIZE] = '\0';
	char *end = NULL;
	unsigned long long credential = strtoull(key, &end, 16);
	if(end == key)
	{
		CHIAKI_LOGE(&global_log, "KZ Play: regist key is not hex, cannot wake up");
		return CHIAKI_ERR_INVALID_DATA;
	}
	return chiaki_discovery_wakeup(&global_log, NULL, host, (uint64_t)credential, ps5);
}

// ---------------------------------------------------------------- registration

typedef struct
{
	ChiakiRegist regist;
	ChiakiLog log;
	KzJsonCb cb;
	int64_t tag;
	char *host;
} KzRegist;

static void regist_cb(ChiakiRegistEvent *event, void *user)
{
	KzRegist *r = user;
	KzStr s = { 0 };
	switch(event->type)
	{
		case CHIAKI_REGIST_EVENT_TYPE_FINISHED_CANCELED:
			ks_raw(&s, "{\"type\":\"canceled\"}");
			break;
		case CHIAKI_REGIST_EVENT_TYPE_FINISHED_FAILED:
			ks_raw(&s, "{\"type\":\"failed\"}");
			break;
		case CHIAKI_REGIST_EVENT_TYPE_FINISHED_SUCCESS:
		{
			ChiakiRegisteredHost *h = event->registered_host;
			ks_fmt(&s, "{\"type\":\"success\",\"target\":%d", (int)h->target);
			ks_raw(&s, ",\"nickname\":"); ks_jstrn(&s, h->server_nickname, sizeof(h->server_nickname));
			ks_raw(&s, ",\"mac\":"); ks_hex(&s, h->server_mac, sizeof(h->server_mac));
			ks_raw(&s, ",\"regist_key\":"); ks_hex(&s, (const uint8_t *)h->rp_regist_key, sizeof(h->rp_regist_key));
			ks_raw(&s, ",\"rp_key\":"); ks_hex(&s, h->rp_key, sizeof(h->rp_key));
			ks_fmt(&s, ",\"rp_key_type\":%u", (unsigned)h->rp_key_type);
			ks_fmt(&s, ",\"console_pin\":%u}", (unsigned)h->console_pin);
			break;
		}
		default:
			ks_raw(&s, "{\"type\":\"failed\"}");
			break;
	}
	kz_emit(r->cb, r->tag, &s);
}

KZ_EXPORT void *kz_regist_start(int target, const char *host, bool broadcast,
		const uint8_t *psn_account_id8, uint32_t pin, uint32_t console_pin,
		KzJsonCb cb, int64_t tag, int *err_out)
{
	ChiakiErrorCode err = CHIAKI_ERR_SUCCESS;
	KzRegist *r = calloc(1, sizeof(KzRegist));
	if(!r)
	{
		err = CHIAKI_ERR_MEMORY;
		goto beach;
	}
	kz_platform_log_init(&r->log);
	r->cb = cb;
	r->tag = tag;
	r->host = strdup(host ? host : "");

	ChiakiRegistInfo info = { 0 };
	info.target = (ChiakiTarget)target;
	info.host = r->host;
	info.broadcast = broadcast;
	info.psn_online_id = NULL;
	if(psn_account_id8)
		memcpy(info.psn_account_id, psn_account_id8, sizeof(info.psn_account_id));
	info.pin = pin;
	info.console_pin = console_pin;
	info.holepunch_info = NULL;
	info.rudp = NULL;

	err = chiaki_regist_start(&r->regist, &r->log, &info, regist_cb, r);
	if(err != CHIAKI_ERR_SUCCESS)
	{
		kz_platform_log_fini(&r->log);
		free(r->host);
		free(r);
		r = NULL;
	}
beach:
	if(err_out)
		*err_out = err;
	return r;
}

KZ_EXPORT void kz_regist_stop(void *regist)
{
	KzRegist *r = regist;
	if(r)
		chiaki_regist_stop(&r->regist);
}

KZ_EXPORT void kz_regist_free(void *regist)
{
	KzRegist *r = regist;
	if(!r)
		return;
	chiaki_regist_fini(&r->regist);
	kz_platform_log_fini(&r->log);
	free(r->host);
	free(r);
}

// ---------------------------------------------------------------- session

typedef struct
{
	ChiakiSession session;
	ChiakiLog log;
	KzMedia *media;
	KzJsonCb cb;
	int64_t tag;
	char *host;
	bool session_initialized;
	ChiakiHolepunchSession holepunch; // owned by session once chiaki_session_init ran
} KzSession;

static void session_event_cb(ChiakiEvent *event, void *user)
{
	KzSession *ks = user;
	KzStr s = { 0 };
	switch(event->type)
	{
		case CHIAKI_EVENT_CONNECTED:
			ks_raw(&s, "{\"type\":\"connected\"}");
			break;
		case CHIAKI_EVENT_LOGIN_PIN_REQUEST:
			ks_fmt(&s, "{\"type\":\"login_pin_request\",\"incorrect\":%s}",
					event->login_pin_request.pin_incorrect ? "true" : "false");
			break;
		case CHIAKI_EVENT_QUIT:
			ks_fmt(&s, "{\"type\":\"quit\",\"reason\":%d,\"is_error\":%s",
					(int)event->quit.reason,
					chiaki_quit_reason_is_error(event->quit.reason) ? "true" : "false");
			ks_raw(&s, ",\"reason_str\":"); ks_jstr(&s, chiaki_quit_reason_string(event->quit.reason));
			ks_raw(&s, ",\"message\":"); ks_jstr(&s, event->quit.reason_str);
			ks_raw(&s, "}");
			break;
		case CHIAKI_EVENT_RUMBLE:
			ks_fmt(&s, "{\"type\":\"rumble\",\"left\":%u,\"right\":%u}",
					(unsigned)event->rumble.left, (unsigned)event->rumble.right);
			break;
		case CHIAKI_EVENT_HOLEPUNCH:
			ks_fmt(&s, "{\"type\":\"holepunch\",\"finished\":%s}",
					event->data_holepunch.finished ? "true" : "false");
			break;
		case CHIAKI_EVENT_REGIST:
		{
			ChiakiRegisteredHost *h = &event->host;
			ks_fmt(&s, "{\"type\":\"regist\",\"target\":%d", (int)h->target);
			ks_raw(&s, ",\"nickname\":"); ks_jstrn(&s, h->server_nickname, sizeof(h->server_nickname));
			ks_raw(&s, ",\"mac\":"); ks_hex(&s, h->server_mac, sizeof(h->server_mac));
			ks_raw(&s, ",\"regist_key\":"); ks_hex(&s, (const uint8_t *)h->rp_regist_key, sizeof(h->rp_regist_key));
			ks_raw(&s, ",\"rp_key\":"); ks_hex(&s, h->rp_key, sizeof(h->rp_key));
			ks_raw(&s, "}");
			break;
		}
		case CHIAKI_EVENT_NICKNAME_RECEIVED:
			ks_raw(&s, "{\"type\":\"nickname\",\"name\":");
			ks_jstrn(&s, event->server_nickname, sizeof(event->server_nickname));
			ks_raw(&s, "}");
			break;
		default:
			return;
	}
	kz_emit(ks->cb, ks->tag, &s);
}

// PS5/PS4 tells us the current screen may not be streamed (video apps, some game scenes).
// chiaki calls this without a NULL check, so it must always be set.
static void session_cantdisplay_cb(void *user, bool cant_display)
{
	KzSession *ks = user;
	KzStr s = { 0 };
	ks_fmt(&s, "{\"type\":\"cantdisplay\",\"value\":%s}", cant_display ? "true" : "false");
	kz_emit(ks->cb, ks->tag, &s);
}

static void *session_create(const char *host, bool ps5,
		const uint8_t *regist_key16, const uint8_t *rp_key16, const uint8_t *psn_account_id8,
		int resolution, int fps, int codec, const char *psn_token,
		KzJsonCb cb, int64_t tag, int *err_out)
{
	ChiakiErrorCode err = CHIAKI_ERR_SUCCESS;
	KzSession *ks = calloc(1, sizeof(KzSession));
	if(!ks)
	{
		err = CHIAKI_ERR_MEMORY;
		goto beach;
	}
	kz_platform_log_init(&ks->log);
	ks->cb = cb;
	ks->tag = tag;
	ks->host = strdup(host ? host : "");

	ChiakiConnectInfo ci;
	memset(&ci, 0, sizeof(ci));
	ci.ps5 = ps5;
	ci.host = ks->host;
	if(regist_key16)
		memcpy(ci.regist_key, regist_key16, sizeof(ci.regist_key));
	if(rp_key16)
		memcpy(ci.morning, rp_key16, sizeof(ci.morning));
	if(psn_account_id8)
		memcpy(ci.psn_account_id, psn_account_id8, sizeof(ci.psn_account_id));
	chiaki_connect_video_profile_preset(&ci.video_profile,
			(ChiakiVideoResolutionPreset)resolution, (ChiakiVideoFPSPreset)fps);
	ci.video_profile.codec = ps5 ? (ChiakiCodec)codec : CHIAKI_CODEC_H264;
	// PS4 (non-Pro) can't do 1080p: let the lib step down instead of failing.
	ci.video_profile_auto_downgrade = true;
	ci.enable_keyboard = false;
	ci.enable_dualsense = ps5;
	ci.packet_loss_max = 0.05;
	ci.enable_idr_on_fec_failure = true;

	ks->media = kz_media_new(&ks->log, &ci, &err);
	if(!ks->media)
		goto error;

	if(psn_token)
	{
		// Remote Play over the internet: PSN signalling + UDP hole punching.
		ks->holepunch = chiaki_holepunch_session_init(psn_token, &ks->log);
		if(!ks->holepunch)
		{
			err = CHIAKI_ERR_MEMORY;
			kz_media_free(ks->media);
			goto error;
		}
		ci.holepunch_session = ks->holepunch;
	}

	err = chiaki_session_init(&ks->session, &ci, &ks->log);
	if(err != CHIAKI_ERR_SUCCESS)
	{
		CHIAKI_LOGE(&ks->log, "KZ Play: session init failed: %s", chiaki_error_string(err));
		kz_media_free(ks->media); // session_init already released the holepunch session
		goto error;
	}
	ks->session_initialized = true;
	chiaki_session_set_event_cb(&ks->session, session_event_cb, ks);
	ChiakiCtrlDisplaySink display_sink = { .user = ks, .cantdisplay_cb = session_cantdisplay_cb };
	chiaki_session_ctrl_set_display_sink(&ks->session, &display_sink);
	kz_media_attach(ks->media, &ks->session);
	goto beach;

error:
	kz_platform_log_fini(&ks->log);
	free(ks->host);
	free(ks);
	ks = NULL;
beach:
	if(err_out)
		*err_out = err;
	return ks;
}

KZ_EXPORT void *kz_session_create(const char *host, bool ps5,
		const uint8_t *regist_key16, const uint8_t *rp_key16, const uint8_t *psn_account_id8,
		int resolution, int fps, int codec,
		KzJsonCb cb, int64_t tag, int *err_out)
{
	return session_create(host, ps5, regist_key16, rp_key16, psn_account_id8,
			resolution, fps, codec, NULL, cb, tag, err_out);
}

KZ_EXPORT void *kz_session_create_psn(const char *psn_token, bool ps5, const uint8_t *psn_account_id8,
		int resolution, int fps, int codec,
		KzJsonCb cb, int64_t tag, int *err_out)
{
	// host is unused for PSN sessions; regist keys are obtained over PSN on every connect.
	return session_create("psn", ps5, NULL, NULL, psn_account_id8,
			resolution, fps, codec, psn_token, cb, tag, err_out);
}

static bool parse_hex_exact(const char *hex, uint8_t *out, size_t out_size)
{
	if(!hex || strlen(hex) != out_size * 2)
		return false;
	for(size_t i = 0; i < out_size; i++)
	{
		unsigned int v;
		if(sscanf(hex + i * 2, "%2x", &v) != 1)
			return false;
		out[i] = (uint8_t)v;
	}
	return true;
}

KZ_EXPORT int kz_session_psn_connect(void *session, const char *console_duid_hex, bool ps5)
{
	KzSession *ks = session;
	if(!ks || !ks->holepunch)
		return CHIAKI_ERR_INVALID_DATA;
	uint8_t duid[32];
	if(!parse_hex_exact(console_duid_hex, duid, sizeof(duid)))
	{
		CHIAKI_LOGE(&ks->log, "KZ Play: bad console duid");
		return CHIAKI_ERR_INVALID_DATA;
	}
	ChiakiHolepunchConsoleType type = ps5 ? CHIAKI_HOLEPUNCH_CONSOLE_TYPE_PS5 : CHIAKI_HOLEPUNCH_CONSOLE_TYPE_PS4;
	ChiakiErrorCode err = chiaki_holepunch_upnp_discover(ks->holepunch);
	if(err != CHIAKI_ERR_SUCCESS)
	{
		CHIAKI_LOGE(&ks->log, "KZ Play: upnp discover failed: %s", chiaki_error_string(err));
		return err;
	}
	err = chiaki_holepunch_session_create(ks->holepunch);
	if(err != CHIAKI_ERR_SUCCESS)
	{
		CHIAKI_LOGE(&ks->log, "KZ Play: PSN session create failed: %s", chiaki_error_string(err));
		return err;
	}
	err = holepunch_session_create_offer(ks->holepunch);
	if(err != CHIAKI_ERR_SUCCESS)
	{
		CHIAKI_LOGE(&ks->log, "KZ Play: PSN offer failed: %s", chiaki_error_string(err));
		return err;
	}
	err = chiaki_holepunch_session_start(ks->holepunch, duid, type);
	if(err != CHIAKI_ERR_SUCCESS)
	{
		CHIAKI_LOGE(&ks->log, "KZ Play: PSN session start failed: %s", chiaki_error_string(err));
		return err;
	}
	err = chiaki_holepunch_session_punch_hole(ks->holepunch, CHIAKI_HOLEPUNCH_PORT_TYPE_CTRL);
	if(err != CHIAKI_ERR_SUCCESS)
		CHIAKI_LOGE(&ks->log, "KZ Play: ctrl hole punch failed: %s", chiaki_error_string(err));
	return err;
}

KZ_EXPORT void kz_session_psn_cancel(void *session)
{
	KzSession *ks = session;
	if(ks && ks->holepunch)
		chiaki_holepunch_main_thread_cancel(ks->holepunch, true);
}

KZ_EXPORT int kz_session_start(void *session)
{
	KzSession *ks = session;
	return ks ? chiaki_session_start(&ks->session) : CHIAKI_ERR_INVALID_DATA;
}

KZ_EXPORT int kz_session_stop(void *session)
{
	KzSession *ks = session;
	return ks ? chiaki_session_stop(&ks->session) : CHIAKI_ERR_INVALID_DATA;
}

KZ_EXPORT int kz_session_join(void *session)
{
	KzSession *ks = session;
	return ks ? chiaki_session_join(&ks->session) : CHIAKI_ERR_INVALID_DATA;
}

KZ_EXPORT void kz_session_free(void *session)
{
	KzSession *ks = session;
	if(!ks)
		return;
	if(ks->session_initialized)
		chiaki_session_fini(&ks->session);
	kz_media_free(ks->media);
	kz_platform_log_fini(&ks->log);
	free(ks->host);
	free(ks);
}

KZ_EXPORT int kz_session_set_controller(void *session, uint32_t buttons, uint8_t l2, uint8_t r2,
		int16_t left_x, int16_t left_y, int16_t right_x, int16_t right_y)
{
	KzSession *ks = session;
	if(!ks)
		return CHIAKI_ERR_INVALID_DATA;
	ChiakiControllerState state;
	chiaki_controller_state_set_idle(&state);
	state.buttons = buttons;
	state.l2_state = l2;
	state.r2_state = r2;
	state.left_x = left_x;
	state.left_y = left_y;
	state.right_x = right_x;
	state.right_y = right_y;
	return chiaki_session_set_controller_state(&ks->session, &state);
}

KZ_EXPORT int kz_session_set_login_pin(void *session, const char *pin)
{
	KzSession *ks = session;
	if(!ks || !pin)
		return CHIAKI_ERR_INVALID_DATA;
	return chiaki_session_set_login_pin(&ks->session, (const uint8_t *)pin, strlen(pin));
}

KZ_EXPORT int kz_session_goto_bed(void *session)
{
	KzSession *ks = session;
	return ks ? chiaki_session_goto_bed(&ks->session) : CHIAKI_ERR_INVALID_DATA;
}

KZ_EXPORT void kz_session_set_muted(void *session, bool muted)
{
	KzSession *ks = session;
	if(ks)
		kz_media_set_muted(ks->media, muted);
}

// Live connection numbers for the on-screen stats. out[0]=rtt ms (measured at connect),
// out[1]=video bitrate Mbps, out[2]=packet loss 0..1, out[3]=video frame counter (diff it for fps).
// Plain reads of numbers the session threads update; a torn read only shows one odd value.
KZ_EXPORT void kz_session_get_stats(void *session, double *out)
{
	KzSession *ks = session;
	out[0] = out[1] = out[2] = out[3] = 0;
	if(!ks || !ks->session_initialized)
		return;
	ChiakiSession *s = &ks->session;
	out[0] = (double)s->rtt_us / 1000.0;
	out[1] = s->stream_connection.measured_bitrate;
	out[2] = s->stream_connection.congestion_control.packet_loss;
	ChiakiVideoReceiver *vr = s->stream_connection.video_receiver;
	if(vr)
		out[3] = (double)vr->frame_index_prev;
}

// used by platform glue (e.g. Android JNI surface hand-off)
KzMedia *kz_session_get_media(void *session)
{
	KzSession *ks = session;
	return ks ? ks->media : NULL;
}

// ---------------------------------------------------------------- PSN helpers

// Mobile OSes have no CA file OpenSSL can find on its own, and the env/default-path
// fallback did not take effect in this curl build (verified on device). So every
// curl handle chiaki creates gets CURLOPT_CAINFO set explicitly: the link step wraps
// curl_easy_init (-Wl,--wrap=curl_easy_init, see native/CMakeLists.txt).
static char *kz_ca_file = NULL;

#ifdef KZ_IOS
// iOS (ld64 has no --wrap): chiaki-lib is compiled with
// -Dcurl_easy_init=kz_curl_easy_init -Dcurl_easy_getinfo=kz_curl_easy_getinfo.
#define __real_curl_easy_init curl_easy_init
#define __real_curl_easy_getinfo curl_easy_getinfo
#define __wrap_curl_easy_init kz_curl_easy_init
#define __wrap_curl_easy_getinfo kz_curl_easy_getinfo
#else
CURL *__real_curl_easy_init(void);
#endif
CURL *__wrap_curl_easy_init(void)
{
	CURL *c = __real_curl_easy_init();
	if(c && kz_ca_file)
		curl_easy_setopt(c, CURLOPT_CAINFO, kz_ca_file);
	return c;
}

// chiaki's AIA chain repair (PSN push servers send incomplete chains) asks
// CURLINFO_CAINFO for the trust store; that reports curl's *built-in* default,
// which is empty on mobile. Report our bundle instead (-Wl,--wrap=curl_easy_getinfo).
#ifndef KZ_IOS
CURLcode __real_curl_easy_getinfo(CURL *curl, CURLINFO info, ...);
#endif
CURLcode __wrap_curl_easy_getinfo(CURL *curl, CURLINFO info, ...)
{
	va_list ap;
	va_start(ap, info);
	void *arg = va_arg(ap, void *); // every CURLINFO takes exactly one pointer
	va_end(ap);
	if(info == CURLINFO_CAINFO && kz_ca_file && arg)
	{
		*(const char **)arg = kz_ca_file;
		return CURLE_OK;
	}
	return __real_curl_easy_getinfo(curl, info, arg);
}

KZ_EXPORT void kz_set_ca_file(const char *path)
{
	free(kz_ca_file);
	kz_ca_file = path ? strdup(path) : NULL;
}

KZ_EXPORT char *kz_generate_duid(void)
{
	char buf[CHIAKI_DUID_STR_SIZE + 1];
	size_t size = sizeof(buf);
	memset(buf, 0, sizeof(buf));
	if(chiaki_holepunch_generate_client_device_uid(buf, &size) != CHIAKI_ERR_SUCCESS)
		return NULL;
	return strdup(buf);
}

// Blocking (network). json: {"devices":[{"name":..,"duid":hex,"ps5":bool,"enabled":bool}]}
KZ_EXPORT char *kz_psn_list_devices(const char *psn_token, bool ps5, int *err_out)
{
	ChiakiHolepunchDeviceInfo *devices = NULL;
	size_t count = 0;
	ChiakiErrorCode err = chiaki_holepunch_list_devices(psn_token,
			ps5 ? CHIAKI_HOLEPUNCH_CONSOLE_TYPE_PS5 : CHIAKI_HOLEPUNCH_CONSOLE_TYPE_PS4,
			&devices, &count, &global_log);
	if(err_out)
		*err_out = err;
	if(err != CHIAKI_ERR_SUCCESS)
		return NULL;
	KzStr s = { 0 };
	ks_raw(&s, "{\"devices\":[");
	for(size_t i = 0; i < count; i++)
	{
		ChiakiHolepunchDeviceInfo *d = &devices[i];
		if(i)
			ks_raw(&s, ",");
		ks_raw(&s, "{\"name\":"); ks_jstrn(&s, d->device_name, sizeof(d->device_name));
		ks_raw(&s, ",\"duid\":"); ks_hex(&s, d->device_uid, sizeof(d->device_uid));
		ks_fmt(&s, ",\"ps5\":%s,\"enabled\":%s}",
				d->type == CHIAKI_HOLEPUNCH_CONSOLE_TYPE_PS5 ? "true" : "false",
				d->remoteplay_enabled ? "true" : "false");
	}
	ks_raw(&s, "]}");
	chiaki_holepunch_free_device_list(&devices);
	return s.buf;
}

