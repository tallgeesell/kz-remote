// SPDX-License-Identifier: AGPL-3.0-only
// KZ Play iOS media backend: implements kz_media_* (see native/src/kz_media.h) with
// VideoToolbox (H.264/HEVC -> BGRA CVPixelBuffer) and AudioToolbox (Opus -> AudioQueue).

#import <Foundation/Foundation.h>
#import <CoreVideo/CoreVideo.h>

#include "kz_media.h"

NS_ASSUME_NONNULL_BEGIN

/// Called on the decoder thread whenever a new frame is ready.
typedef void (^KzFrameAvailable)(void);

/// Latest decoded frame, retained (+1) for the caller, or NULL.
CVPixelBufferRef _Nullable kz_media_ios_copy_frame(KzMedia *media);
void kz_media_ios_set_frame_callback(KzMedia *media, KzFrameAvailable _Nullable cb);

NS_ASSUME_NONNULL_END
