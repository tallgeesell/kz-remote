# SPDX-License-Identifier: AGPL-3.0-only
# KZ Play native: chiaki-ng lib + kz_bridge (dart:ffi API) + platform media backend.
cmake_minimum_required(VERSION 3.22)
project(kzplay_native C CXX)

set(CHIAKI_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../third_party/chiaki-ng")

# Don't bake this machine's absolute paths (incl. user name) into the shipped .so (__FILE__ etc.).
get_filename_component(KZ_ROOT "${CMAKE_CURRENT_SOURCE_DIR}/.." REALPATH)
foreach(lang C CXX)
	set(CMAKE_${lang}_FLAGS "${CMAKE_${lang}_FLAGS} -ffile-prefix-map=${KZ_ROOT}=kzplay -ffile-prefix-map=${CMAKE_BINARY_DIR}=build")
endforeach()

# Same switches chiaki-ng's own Android Gradle build passes.
set(CHIAKI_ENABLE_TESTS OFF CACHE BOOL "" FORCE)
set(CHIAKI_ENABLE_CLI OFF CACHE BOOL "" FORCE)
set(CHIAKI_ENABLE_GUI OFF CACHE BOOL "" FORCE)
set(CHIAKI_ENABLE_SETSU OFF CACHE STRING "" FORCE)
set(CHIAKI_ENABLE_FFMPEG_DECODER OFF CACHE STRING "" FORCE)
set(CHIAKI_ENABLE_PI_DECODER OFF CACHE STRING "" FORCE)
set(CHIAKI_ENABLE_STEAM_SHORTCUT OFF CACHE BOOL "" FORCE)
set(CHIAKI_ENABLE_STEAMDECK_NATIVE OFF CACHE STRING "" FORCE)
set(CHIAKI_LIB_OPENSSL_EXTERNAL_PROJECT ON CACHE BOOL "" FORCE)
set(CHIAKI_LIB_JSONC_EXTERNAL_PROJECT ON CACHE BOOL "" FORCE)
set(CHIAKI_LIB_MINIUPNPC_EXTERNAL_PROJECT ON CACHE BOOL "" FORCE)
# No CA bundle path exists on mobile; kz_bridge sets CURLOPT_CAINFO on every handle instead.
set(CURL_CA_BUNDLE "none" CACHE STRING "" FORCE)
# curl (Dec 2024 snapshot) closes its eventfd wake-up fd twice in the threaded
# resolver (both pair ends are the same fd). Android's fdsan aborts the app when the
# reused fd number belongs to someone else. Force the pipe() fallback (two real fds).
set(HAVE_EVENTFD 0 CACHE INTERNAL "" FORCE)
set(HAVE_SYS_EVENTFD_H 0 CACHE INTERNAL "" FORCE)
set(CURL_CA_PATH "none" CACHE STRING "" FORCE)

if(IOS)
	# select()-based hole punching instead of libevent (see patches/), no libopus (AudioToolbox decodes Opus)
	add_compile_definitions(KZ_IOS=1)
	set(CHIAKI_ENABLE_ANDROID OFF CACHE BOOL "" FORCE)
	set(CHIAKI_LIB_ENABLE_OPUS OFF CACHE BOOL "" FORCE)
	set(CHIAKI_ENABLE_SPEEX OFF CACHE STRING "" FORCE)
	set(CHIAKI_ENABLE_RUDP ON CACHE STRING "" FORCE)
endif()

if(ANDROID)
	set(CHIAKI_ENABLE_ANDROID ON CACHE BOOL "" FORCE)
	# Audio is decoded by MediaCodec on Android, no libopus needed.
	set(CHIAKI_LIB_ENABLE_OPUS OFF CACHE BOOL "" FORCE)
endif()

# EXCLUDE_FROM_ALL: only build what kzplay_native links (skips chiaki's own JNI app lib).
add_subdirectory("${CHIAKI_DIR}" chiaki EXCLUDE_FROM_ALL)

set(KZ_SOURCES src/kz_bridge.c src/kz_bridge.h src/kz_media.h)

if(ANDROID)
	list(APPEND KZ_SOURCES
		android/kz_media_android.c
		android/log.c
		android/video-decoder.c
		android/audio-decoder.c
		android/audio-output.cpp
		android/kz_recorder.c)
endif()

if(IOS)
	# Static core for the iOS xcframework; the platform media backend (kz_media_*) lives in the
	# Flutter plugin (Obj-C, VideoToolbox/AudioToolbox) and resolves at app link time.
	add_library(kzplay_native STATIC ${KZ_SOURCES})
	# route chiaki's curl handles through kz_bridge (CA bundle), see kz_bridge.c
	target_compile_options(chiaki-lib PRIVATE -include "${CMAKE_CURRENT_SOURCE_DIR}/src/kz_curl_rename.h")
else()
	add_library(kzplay_native SHARED ${KZ_SOURCES})
endif()
target_include_directories(kzplay_native PRIVATE src)
target_link_libraries(kzplay_native chiaki-lib)
set_target_properties(kzplay_native PROPERTIES CXX_STANDARD 14 C_VISIBILITY_PRESET hidden)

if(ANDROID)
	# every curl handle chiaki creates gets our CA bundle (see kz_bridge.c)
	target_link_options(kzplay_native PRIVATE "-Wl,--wrap=curl_easy_init" "-Wl,--wrap=curl_easy_getinfo")
	target_include_directories(kzplay_native PRIVATE android)
	find_library(ANDROID_LIB_LOG log)
	find_library(ANDROID_LIB_MEDIANDK mediandk)
	find_library(ANDROID_LIB_ANDROID android)
	find_package(oboe REQUIRED CONFIG)
	target_link_libraries(kzplay_native "${ANDROID_LIB_LOG}" "${ANDROID_LIB_MEDIANDK}" "${ANDROID_LIB_ANDROID}" oboe::oboe)
endif()
