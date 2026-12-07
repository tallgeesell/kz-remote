// SPDX-License-Identifier: AGPL-3.0-only
// KZ Play — per-platform video/audio backend hooks (Android: MediaCodec+Oboe, iOS: VideoToolbox+AudioQueue).

#ifndef KZ_MEDIA_H
#define KZ_MEDIA_H

#include <chiaki/session.h>
#include <chiaki/log.h>

typedef struct kz_media_t KzMedia;

void kz_platform_log_init(ChiakiLog *log);
void kz_platform_log_fini(ChiakiLog *log);

KzMedia *kz_media_new(ChiakiLog *log, const ChiakiConnectInfo *connect_info, ChiakiErrorCode *err);
// Hooks video sample cb + audio sink into the session. Call after chiaki_session_init.
void kz_media_attach(KzMedia *media, ChiakiSession *session);
void kz_media_set_muted(KzMedia *media, bool muted);
void kz_media_free(KzMedia *media);

// implemented in kz_bridge.c
KzMedia *kz_session_get_media(void *session);

#endif
