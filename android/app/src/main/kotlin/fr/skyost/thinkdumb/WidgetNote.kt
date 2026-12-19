package fr.skyost.thinkdumb

import android.content.Context
import android.graphics.Typeface
import android.os.Parcel
import android.text.SpannableStringBuilder
import android.text.Spanned.SPAN_EXCLUSIVE_EXCLUSIVE
import android.text.TextUtils
import android.text.style.BackgroundColorSpan
import android.text.style.RelativeSizeSpan
import android.text.style.StrikethroughSpan
import android.text.style.StyleSpan
import android.text.style.UnderlineSpan
import org.json.JSONArray
import org.json.JSONException
import java.io.File
import java.io.IOException

/** A scrollable portion of a note, with zero-based navigation metadata. */
internal data class WidgetPage(
    /** Styled blocks that fit in this update. */
    val rows: List<CharSequence>,
    /** Current page after accounting for edits since the last update. */
    val index: Int,
    /** Number of pages in this revision, including an empty note's single page. */
    val count: Int,
)

/** Reads the atomically replaced file in Android's application support directory. */
internal object WidgetNote {
    /** Matches the durable filename in the Flutter NoteStore. */
    private const val FILE_NAME = "note.json"

    /** Keep individual views small while grouping short paragraphs into one layout. */
    private const val ROW_LENGTH = 1024

    /** Android's suggested Binder payload size, also used on pre-Android 11 devices. */
    private const val PAGE_BYTES = 64 * 1024

    /** Room for a row's RemoteViews layout, text style, and click action. */
    private const val ROW_OVERHEAD = 512

    /** Scales of the three Markdown headings, kept modest for narrow widgets. */
    private val HEADING_SCALES = listOf(1.5f, 1.3f, 1.15f)

    /** Measures the encoded spans as well as text. A fixed character limit would
     * lose the tail of long notes and underestimate heavily formatted paragraphs. */
    fun read(context: Context, requestedPage: Int): WidgetPage {
        val content = readRows(context)
        val starts = mutableListOf(0)
        val parcel = Parcel.obtain()
        try {
            var bytes = 0
            for ((index, row) in content.withIndex()) {
                parcel.setDataPosition(0)
                TextUtils.writeToParcel(row, parcel, 0)
                val size = parcel.dataPosition() + ROW_OVERHEAD
                if (bytes > 0 && bytes + size > PAGE_BYTES) {
                    starts.add(index)
                    bytes = 0
                }
                bytes += size
            }
        } finally {
            parcel.recycle()
        }
        val index = requestedPage.coerceIn(starts.indices)
        val end = starts.getOrNull(index + 1) ?: content.size
        return WidgetPage(content.subList(starts[index], end), index, starts.size)
    }

    /** Reads one complete revision for all widgets in an update. */
    private fun readRows(context: Context): List<CharSequence> {
        val file = File(context.filesDir, FILE_NAME)
        if (!file.exists()) return emptyList()
        return try {
            rows(renderPreview(JSONArray(file.readText())))
        } catch (_: IOException) {
            listOf(context.getString(R.string.widget_unavailable))
        } catch (_: JSONException) {
            listOf(context.getString(R.string.widget_unavailable))
        }
    }

    /** Removes the document terminator and keeps inline styles across row boundaries. */
    private fun rows(text: CharSequence): List<CharSequence> {
        if (text.isBlank()) return emptyList()
        val end = if (text.endsWith('\n')) text.length - 1 else text.length
        return buildList {
            var start = 0
            while (start < end) {
                val limit = minOf(start + ROW_LENGTH, end)
                if (limit == end) {
                    add(text.subSequence(start, end))
                    break
                }
                // A row boundary supplies its own line break. Keep deliberate blank lines.
                val newline = (limit downTo start).firstOrNull { text[it] == '\n' }
                if (newline != null) {
                    add(text.subSequence(start, newline))
                    start = newline + 1
                } else {
                    val space = (limit downTo start + 1).firstOrNull { text[it] == ' ' }
                    val cut = when {
                        space != null -> space
                        text[limit].isLowSurrogate() -> limit - 1
                        else -> limit
                    }
                    add(text.subSequence(start, cut))
                    start = if (cut == space) cut + 1 else cut
                }
            }
        }
    }

    /** Parchment stores inline styles on text, but line styles on the terminating newline. */
    private fun renderPreview(operations: JSONArray): CharSequence {
        val text = SpannableStringBuilder()
        val prefixes = LinePrefixes()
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
                if (style.optBoolean("u") || style.has("a")) span(UnderlineSpan())
                if (style.has("bg")) span(BackgroundColorSpan(style.optLong("bg").toInt()))
            }
            // One insert may include several consecutive line breaks.
            var end = start
            for (character in insert) {
                end++
                if (character != '\n') continue
                val prefix = prefixes.next(
                    style?.optString("block"),
                    style?.optInt("indent") ?: 0,
                    style?.optBoolean("checked") ?: false,
                )
                if (prefix.isNotEmpty()) text.insert(lineStart, prefix)
                end += prefix.length
                val heading = style?.optInt("heading") ?: 0
                if (heading > 0) {
                    text.setSpan(StyleSpan(Typeface.BOLD), lineStart, end, SPAN_EXCLUSIVE_EXCLUSIVE)
                    HEADING_SCALES.getOrNull(heading - 1)?.let {
                        text.setSpan(RelativeSizeSpan(it), lineStart, end, SPAN_EXCLUSIVE_EXCLUSIVE)
                    }
                }
                lineStart = end
            }
        }
        return text
    }
}
