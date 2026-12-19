package fr.skyost.thinkdumb

import android.content.Context
import org.json.JSONObject

/** Appearance of one launcher instance. Only the note is shared between widgets. */
internal data class WidgetOptions(
    /** Whether to reserve space for the name and icon. */
    val showTitle: Boolean = true,
    /** Stable text size key shared with the Flutter settings screen. */
    val size: String = "normal",
    /** Background opacity as a percentage, independent of text opacity. */
    val opacity: Int = FULL_OPACITY,
    /** A fixed palette or the current Android day/night resources. */
    val theme: String = "system",
    /** Colour family, independent of the current Android day/night mode. */
    val tint: String = "natural",
) {
    /** Body dimension, including Android's font scaling. */
    val bodySize get() = when (size) {
        "small" -> R.dimen.widget_body_small
        "large" -> R.dimen.widget_body_large
        else -> R.dimen.widget_body_size
    }

    /** Alpha accepted by ImageView.setImageAlpha. */
    val alpha get() = opacity * MAX_ALPHA / FULL_OPACITY

    /** Stable preference keys select the generated Android colour resources. */
    val paper get() = when (tint) {
        "honey" -> themed(R.color.widget_paper_honey, R.color.widget_paper_honey_light, R.color.widget_paper_honey_dark)
        "peach" -> themed(R.color.widget_paper_peach, R.color.widget_paper_peach_light, R.color.widget_paper_peach_dark)
        "rose" -> themed(R.color.widget_paper_rose, R.color.widget_paper_rose_light, R.color.widget_paper_rose_dark)
        "lavender" -> themed(R.color.widget_paper_lavender, R.color.widget_paper_lavender_light, R.color.widget_paper_lavender_dark)
        "sky" -> themed(R.color.widget_paper_sky, R.color.widget_paper_sky_light, R.color.widget_paper_sky_dark)
        "mint" -> themed(R.color.widget_paper_mint, R.color.widget_paper_mint_light, R.color.widget_paper_mint_dark)
        else -> themed(R.color.widget_paper_natural, R.color.widget_paper_natural_light, R.color.widget_paper_natural_dark)
    }

    /** Foreground resource for the chosen theme. */
    val ink get() = themed(R.color.widget_ink, R.color.widget_ink_light, R.color.widget_ink_dark)

    /** Resolves fixed selections while leaving the system resource adaptive. */
    private fun themed(system: Int, light: Int, dark: Int) = when (theme) {
        "light" -> light
        "dark" -> dark
        else -> system
    }

    /** Converts validated settings to platform channel primitives. */
    fun toMap() = mapOf("showTitle" to showTitle, "size" to size, "opacity" to opacity, "theme" to theme, "tint" to tint)

    /** Saves the complete appearance atomically under the Android widget ID. */
    fun save(context: Context, id: Int) {
        preferences(context).edit().putString(id.toString(), JSONObject(toMap()).toString()).apply()
    }

    /** Storage and decoding shared by the activity and the receiver. */
    companion object {
        /** Highest selectable background opacity. */
        private const val FULL_OPACITY = 100

        /** Upper bound of Android's eight-bit alpha channel. */
        private const val MAX_ALPHA = 255

        /** Private appearance store, separate from the note and plugin data. */
        private fun preferences(context: Context) =
            context.getSharedPreferences("widget_appearance", Context.MODE_PRIVATE)

        /** Opens a new or previously configured widget. */
        fun read(context: Context, id: Int): WidgetOptions {
            val value = preferences(context).getString(id.toString(), null) ?: return WidgetOptions()
            return decode(JSONObject(value))
        }

        /** Accepts a saved value or a complete draft submitted by Flutter. */
        fun decode(value: JSONObject): WidgetOptions {
            val defaults = WidgetOptions()
            return WidgetOptions(
                showTitle = value.optBoolean("showTitle", defaults.showTitle),
                size = value.optString("size", defaults.size),
                opacity = value.optInt("opacity", defaults.opacity).coerceIn(0, FULL_OPACITY),
                theme = value.optString("theme", defaults.theme),
                tint = value.optString("tint", defaults.tint),
            )
        }

        /** Prevents a recycled launcher ID from inheriting another widget's options. */
        fun remove(context: Context, ids: IntArray) {
            val editor = preferences(context).edit()
            ids.forEach { editor.remove(it.toString()) }
            editor.apply()
        }
    }
}
