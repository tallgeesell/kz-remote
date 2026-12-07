// SPDX-License-Identifier: AGPL-3.0-only
package com.tataku.kzplay

import android.app.Activity
import android.content.Intent
import android.os.Bundle

/** Keeps shared text (PSN redirect URL) for Dart, then brings the existing app task back. */
class ShareReceiverActivity : Activity() {
    companion object {
        @Volatile
        var pendingText: String? = null
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (intent?.action == Intent.ACTION_SEND) {
            intent.getStringExtra(Intent.EXTRA_TEXT)?.let { pendingText = it }
        }
        packageManager.getLaunchIntentForPackage(packageName)?.let {
            it.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED)
            startActivity(it)
        }
        finish()
    }
}
