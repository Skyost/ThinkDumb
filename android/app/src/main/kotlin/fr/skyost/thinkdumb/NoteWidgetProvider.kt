package fr.skyost.thinkdumb

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import androidx.core.widget.RemoteViewsCompat
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.util.concurrent.Executors

/** Serializes file reads and launcher updates so an older save cannot win a race. */
private val widgetUpdates = Executors.newSingleThreadExecutor()

/** The obsolete text preference can be discarded once the private file is the source. */
private const val LEGACY_PREVIEW = "preview"

/** Explicit navigation action handled only by this private receiver. */
private const val TURN_PAGE = "fr.skyost.thinkdumb.action.TURN_PAGE"

/** The target page of a read-only navigation action. */
private const val PAGE_INDEX = "page"

/** All widget instances follow the same note, with independent presentation settings. */
class NoteWidgetProvider : HomeWidgetProvider() {
    /** Navigation changes only the tapped instance and never rewrites the note. */
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != TURN_PAGE) {
            super.onReceive(context, intent)
            return
        }
        val id = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
        if (id == AppWidgetManager.INVALID_APPWIDGET_ID) return
        update(context, AppWidgetManager.getInstance(context), intArrayOf(id), intent.getIntExtra(PAGE_INDEX, 0))
    }

    /** Keeps file reads and compatibility adapter work off the receiver's main thread. */
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        if (widgetData.contains(LEGACY_PREVIEW)) widgetData.edit().remove(LEGACY_PREVIEW).apply()
        update(context, appWidgetManager, appWidgetIds, 0)
    }

    /** Removes only the settings belonging to widgets the user has removed. */
    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        WidgetOptions.remove(context, appWidgetIds)
    }

    /** Holds the broadcast open until Android has received the new collection. */
    private fun update(context: Context, manager: AppWidgetManager, ids: IntArray, requestedPage: Int) {
        if (ids.isEmpty()) return
        val pending = goAsync()
        widgetUpdates.execute {
            try {
                val page = WidgetNote.read(context, requestedPage)
                for (id in ids) {
                    val options = WidgetOptions.read(context, id)
                    manager.updateAppWidget(id, render(context, id, options, page))
                }
            } finally {
                pending.finish()
            }
        }
    }

    /** Builds a scrollable body and an optional fixed header with a shared edit action. */
    private fun render(context: Context, id: Int, options: WidgetOptions, page: WidgetPage): RemoteViews {
        // Alternating layout IDs makes the host start each page at the top. Scrolling
        // to item zero alone can leave a partially visible, multi-line row clipped.
        val layout = if (page.index % 2 == 0) R.layout.note_widget else R.layout.note_widget_alternate
        val views = RemoteViews(context.packageName, layout)
        val launch = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
        val size = context.resources.getDimension(options.bodySize)
        views.setViewVisibility(R.id.widget_top, if (options.showTitle || page.count > 1) View.VISIBLE else View.GONE)
        views.setViewVisibility(R.id.widget_pages, if (page.count > 1) View.VISIBLE else View.GONE)
        if (page.count > 1) {
            views.setTextViewText(R.id.widget_page, context.getString(R.string.widget_page, page.index + 1, page.count))
            views.applyColor(context, R.id.widget_page, "setTextColor", options.ink)
            views.pageButton(context, id, options, R.id.widget_previous, page.index - 1, page.count)
            views.pageButton(context, id, options, R.id.widget_next, page.index + 1, page.count)
        }
        views.setViewVisibility(R.id.widget_header, if (options.showTitle) View.VISIBLE else View.GONE)
        views.setInt(R.id.widget_paper, "setImageAlpha", options.alpha)
        views.applyColor(context, R.id.widget_paper, "setColorFilter", options.paper)
        views.applyColor(context, R.id.widget_title, "setTextColor", options.ink)
        views.applyColor(context, R.id.note_empty, "setTextColor", options.ink)
        views.setTextViewTextSize(R.id.note_empty, TypedValue.COMPLEX_UNIT_PX, size)
        views.setOnClickPendingIntent(R.id.note_widget, launch)
        views.setEmptyView(R.id.note_list, R.id.note_empty)
        views.setPendingIntentTemplate(R.id.note_list, launch)

        val items = RemoteViewsCompat.RemoteCollectionItems.Builder().setViewTypeCount(1)
        for ((index, text) in page.rows.withIndex()) {
            val row = RemoteViews(context.packageName, R.layout.note_widget_row)
            row.setTextViewText(R.id.note_text, text)
            row.setTextViewTextSize(R.id.note_text, TypedValue.COMPLEX_UNIT_PX, size)
            row.applyColor(context, R.id.note_text, "setTextColor", options.ink)
            // The immutable template always opens the editor, even for checklist items.
            row.setOnClickFillInIntent(R.id.note_text, Intent())
            items.addItem(index.toLong(), row)
        }
        RemoteViewsCompat.setRemoteAdapter(context, views, id, R.id.note_list, items.build())
        return views
    }

    /** Gives each widget and destination a distinct immutable navigation intent. */
    private fun RemoteViews.pageButton(context: Context, id: Int, options: WidgetOptions, button: Int, target: Int, count: Int) {
        val enabled = target in 0 until count
        setViewVisibility(button, if (enabled) View.VISIBLE else View.INVISIBLE)
        if (!enabled) return
        applyColor(context, button, "setColorFilter", options.ink)
        val intent = Intent(context, NoteWidgetProvider::class.java).apply {
            action = TURN_PAGE
            data = Uri.fromParts("thinkdumb", "widget/$id/page/$target", null)
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id)
            putExtra(PAGE_INDEX, target)
        }
        setOnClickPendingIntent(button, PendingIntent.getBroadcast(context, id, intent, PendingIntent.FLAG_IMMUTABLE))
    }

    /** Lets the launcher resolve day/night resources again when Android changes theme. */
    private fun RemoteViews.applyColor(context: Context, view: Int, method: String, color: Int) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            setColor(view, method, color)
        } else {
            setInt(view, method, context.getColor(color))
        }
    }
}
