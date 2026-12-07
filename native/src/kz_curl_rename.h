// SPDX-License-Identifier: AGPL-3.0-only
// iOS only: force-included into chiaki-lib so its curl handles go through kz_bridge
// (CA bundle injection). ld64 has no --wrap, so rename at compile time instead.
#ifndef KZ_CURL_RENAME_H
#define KZ_CURL_RENAME_H
#include <curl/curl.h>
CURL *kz_curl_easy_init(void);
CURLcode kz_curl_easy_getinfo(CURL *curl, CURLINFO info, ...);
#undef curl_easy_getinfo
#define curl_easy_init kz_curl_easy_init
#define curl_easy_getinfo kz_curl_easy_getinfo
#endif
