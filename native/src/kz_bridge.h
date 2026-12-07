// SPDX-License-Identifier: AGPL-3.0-only
// KZ Play — flat C API over chiaki-ng's lib for dart:ffi.
//
// All callbacks deliver a malloc'd, NUL-terminated JSON string. The receiver
// (Dart) owns it and must release it with kz_free(). Callbacks fire on
// chiaki-internal threads; on the Dart side bind them with
// NativeCallable.listener.

#ifndef KZ_BRIDGE_H
#define KZ_BRIDGE_H

#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define KZ_EXPORT __attribute__((visibility("default"))) __attribute__((used))

typedef void (*KzJsonCb)(int64_t tag, char *json);

KZ_EXPORT int kz_init(void);
KZ_EXPORT void kz_free(void *p);
KZ_EXPORT const char *kz_error_string(int err);

// ---- discovery (LAN broadcast) ----
// cb json: {"hosts":[{"state":"ready|standby|unknown","addr":..,"name":..,"type":"PS4|PS5",
//          "id":..,"system_version":..,"app_name":..,"app_titleid":..}]}
KZ_EXPORT void *kz_discovery_start(KzJsonCb cb, int64_t tag, int *err_out);
KZ_EXPORT void kz_discovery_stop(void *discovery);
// regist_key: the rp_regist_key bytes from registration (16 bytes, ascii hex + \0 pad).
KZ_EXPORT int kz_wakeup(const char *host, const uint8_t *regist_key16, bool ps5);

// ---- registration (PIN shown on console) ----
// target: ChiakiTarget (PS4 = 1000 (PS4_10), PS5 = 1000100 (PS5_1)).
// cb json: {"type":"success", "target":int, "nickname":str, "mac":hex,
//           "regist_key":hex(16 bytes), "rp_key":hex(16 bytes), "rp_key_type":int}
//          | {"type":"failed"} | {"type":"canceled"}
KZ_EXPORT void *kz_regist_start(int target, const char *host, bool broadcast,
		const uint8_t *psn_account_id8, uint32_t pin, uint32_t console_pin,
		KzJsonCb cb, int64_t tag, int *err_out);
KZ_EXPORT void kz_regist_stop(void *regist);
KZ_EXPORT void kz_regist_free(void *regist);

// ---- streaming session ----
// resolution: ChiakiVideoResolutionPreset (1=360p 2=540p 3=720p 4=1080p), fps: 30|60
// codec: 0=H264 1=H265 2=H265_HDR (forced to H264 for PS4)
// cb json: {"type":"connected"} | {"type":"login_pin_request","incorrect":bool}
//          | {"type":"quit","reason":int,"reason_str":str,"is_error":bool,"message":str}
//          | {"type":"rumble","left":int,"right":int} | {"type":"nickname","name":str}
KZ_EXPORT void *kz_session_create(const char *host, bool ps5,
		const uint8_t *regist_key16, const uint8_t *rp_key16, const uint8_t *psn_account_id8,
		int resolution, int fps, int codec,
		KzJsonCb cb, int64_t tag, int *err_out);
KZ_EXPORT int kz_session_start(void *session);
KZ_EXPORT int kz_session_stop(void *session);
KZ_EXPORT int kz_session_join(void *session);
KZ_EXPORT void kz_session_free(void *session);
KZ_EXPORT int kz_session_set_controller(void *session, uint32_t buttons, uint8_t l2, uint8_t r2,
		int16_t left_x, int16_t left_y, int16_t right_x, int16_t right_y);
KZ_EXPORT int kz_session_set_login_pin(void *session, const char *pin);
KZ_EXPORT int kz_session_goto_bed(void *session);
// ---- Remote Play over the internet (PSN hole punching) ----
// Point OpenSSL at a PEM bundle (Android exports the system store at startup). Call before kz_init.
KZ_EXPORT void kz_set_ca_file(const char *path);
// Client device id to pass as `duid` in the PSN login URL. Caller frees with kz_free.
KZ_EXPORT char *kz_generate_duid(void);
// Blocking network call. Returns malloc'd json {"devices":[{"name","duid","ps5","enabled"}]} or NULL.
KZ_EXPORT char *kz_psn_list_devices(const char *psn_token, bool ps5, int *err_out);
// Session that connects through PSN; registration happens inside the session (no PIN).
// Extra events: {"type":"holepunch","finished":bool} | {"type":"regist", ...keys}
KZ_EXPORT void *kz_session_create_psn(const char *psn_token, bool ps5, const uint8_t *psn_account_id8,
		int resolution, int fps, int codec,
		KzJsonCb cb, int64_t tag, int *err_out);
// Blocking: PSN session + control hole punch. Call before kz_session_start.
KZ_EXPORT int kz_session_psn_connect(void *session, const char *console_duid_hex, bool ps5);
// Aborts a running kz_session_psn_connect from another thread.
KZ_EXPORT void kz_session_psn_cancel(void *session);

// Mute/unmute audio output (used for silent video tests).
KZ_EXPORT void kz_session_set_muted(void *session, bool muted);

// out[4]: rtt ms, bitrate Mbps, packet loss 0..1, video frame counter.
KZ_EXPORT void kz_session_get_stats(void *session, double *out);

#ifdef __cplusplus
}
#endif

#endif
