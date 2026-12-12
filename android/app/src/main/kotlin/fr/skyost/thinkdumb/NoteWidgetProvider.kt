package fr.skyost.thinkdumb

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Typeface
import android.text.SpannableStringBuilder
import android.text.Spanned.SPAN_EXCLUSIVE_EXCLUSIVE
import android.text.style.BackgroundColorSpan
import android.text.style.StrikethroughSpan
import android.text.style.StyleSpan
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONException

/** Shared preference populated with a bounded Delta by the Flutter app. */
private const val PREVIEW_KEY = "preview"

/** All widget instances follow the same note. Android can redraw it without starting Flutter. */
class NoteWidgetProvider : HomeWidgetProvider() {
    /** Replaces every installed preview and assigns a single launch action to its root. */
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val preview = try {
            renderPreview(JSONArray(widgetData.getString(PREVIEW_KEY, null) ?: "[]"))
        } catch (_: JSONException) {
            // An obsolete preview must never prevent opening the original note.
            ""
        }

        val views = RemoteViews(context.packageName, R.layout.note_widget)
        // Launchers may reuse the previous TextView. Explicitly clear deleted text.
        views.setTextViewText(R.id.note_text, if (preview.isBlank()) "" else preview)
        // The entire preview is read-only. Even a checkbox just opens the app.
        views.setOnClickPendingIntent(
            R.id.note_widget,
            HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
        )
        appWidgetManager.updateAppWidget(appWidgetIds, views)
    }

    /** Parchment stores inline styles on text, but list styles on the terminating newline. */
    private fun renderPreview(operations: JSONArray): CharSequence {
        val text = SpannableStringBuilder()
        var lineStart = 0
        for (index in 0 until operations.length()) {
            val operation = operations.getJSONObject(index)
            val insert = operation.opt("insert") as? String ?: continue
            val style = operation.optJSONObject("attributes")
            val start = text.length
            text.append(insert)
            if (style != null && text.length > start) {
                /** Limits each inline attribute to the current text insertion. */
                fun span(value: Any) = text.setSpan(value, start, text.length, SPAN_EXCLUSIVE_EXCLUSIVE)
                if (style.optBoolean("b")) span(StyleSpan(Typeface.BOLD))
                if (style.optBoolean("i")) span(StyleSpan(Typeface.ITALIC))
                if (style.optBoolean("s")) span(StrikethroughSpan())
                if (style.has("bg")) span(BackgroundColorSpan(style.optLong("bg").toInt()))
            }
            // One insert may include several consecutive line breaks.
            var end = start
            for (character in insert) {
                end++
                if (character != '\n') continue
                val prefix = when (style?.optString("block")) {
                    "ul" -> "•  "
                    "cl" -> if (style.optBoolean("checked")) "☑  " else "☐  "
                    else -> ""
                }
                if (prefix.isNotEmpty()) text.insert(lineStart, prefix)
                end += prefix.length
                lineStart = end
            }
        }
        return text
    }
}
