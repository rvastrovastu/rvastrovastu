package com.rvastrovastu.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.BitmapFactory
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.io.File

/**
 * Tulsi Angan on the home screen: the app draws the plant into an image
 * ("angan_image") and writes the plant's name and today's status.
 */
class AnganWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val path = widgetData.getString("angan_image", null)
        val title = widgetData.getString("angan_title", null)
            ?: context.getString(R.string.angan_widget_name)
        val status = widgetData.getString("angan_status", null)
            ?: context.getString(R.string.angan_widget_empty)
        val bitmap = try {
            if (path != null && File(path).exists()) BitmapFactory.decodeFile(path) else null
        } catch (e: Exception) {
            null
        }

        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.angan_widget).apply {
                if (bitmap != null) {
                    setImageViewBitmap(R.id.angan_image, bitmap)
                    setViewVisibility(R.id.angan_image, View.VISIBLE)
                } else {
                    setViewVisibility(R.id.angan_image, View.GONE)
                }
                setTextViewText(R.id.angan_title, title)
                setTextViewText(R.id.angan_status, status)
                setOnClickPendingIntent(
                    R.id.angan_root,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
                )
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
