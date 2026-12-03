package com.example.flutter_test_logger

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent

/**
 * Home screen widget that looks like the note input field.
 * Android widgets cannot contain text fields, so a tap opens the app
 * with the cursor already in the new note field (captainsjournal://new-note).
 */
class NoteInputWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        val launch = HomeWidgetLaunchIntent.getActivity(
            context,
            MainActivity::class.java,
            Uri.parse("captainsjournal://new-note"),
        )
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.note_input_widget)
            views.setOnClickPendingIntent(R.id.widget_root, launch)
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
