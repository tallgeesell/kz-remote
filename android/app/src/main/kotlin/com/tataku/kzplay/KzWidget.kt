// SPDX-License-Identifier: AGPL-3.0-only
package com.tataku.kzplay

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/**
 * 홈 화면 위젯: 마지막으로 연결한 콘솔 이름 + [켜기] [연결].
 * 연결 키는 앱의 보안 저장소에만 있으므로 버튼은 앱을 열고 그 동작을 바로 실행한다(intent extra kz_action).
 */
class KzWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) manager.updateAppWidget(id, views(context))
    }

    companion object {
        const val EXTRA_ACTION = "kz_action"
        private const val PREFS = "kz_widget"

        /** 앱에서 콘솔에 연결할 때마다 부른다. kind = "lan" | "psn" (이름만 저장, 비밀 아님). */
        fun saveLast(context: Context, kind: String, id: String, name: String) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
                .putString("kind", kind).putString("id", id).putString("name", name).apply()
            refresh(context)
        }

        fun last(context: Context): Map<String, String>? {
            val p = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val kind = p.getString("kind", null) ?: return null
            val id = p.getString("id", null) ?: return null
            return mapOf("kind" to kind, "id" to id, "name" to (p.getString("name", null) ?: ""))
        }

        fun refresh(context: Context) {
            val m = AppWidgetManager.getInstance(context)
            val ids = m.getAppWidgetIds(ComponentName(context, KzWidget::class.java))
            if (ids.isNotEmpty()) m.updateAppWidget(ids, views(context))
        }

        private fun views(context: Context): RemoteViews {
            val v = RemoteViews(context.packageName, R.layout.kz_widget)
            val name = last(context)?.get("name")
            if (!name.isNullOrEmpty()) v.setTextViewText(R.id.kz_widget_name, name)
            v.setOnClickPendingIntent(R.id.kz_widget_wake, open(context, "wake", 1))
            v.setOnClickPendingIntent(R.id.kz_widget_connect, open(context, "connect", 2))
            v.setOnClickPendingIntent(R.id.kz_widget_root, open(context, null, 3))
            return v
        }

        private fun open(context: Context, action: String?, req: Int): PendingIntent {
            val i = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
                if (action != null) putExtra(EXTRA_ACTION, action)
            }
            return PendingIntent.getActivity(context, req, i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        }
    }
}
