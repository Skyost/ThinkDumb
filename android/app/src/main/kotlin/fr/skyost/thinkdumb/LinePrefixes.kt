package fr.skyost.thinkdumb

/** Turns Parchment line styles into plain text, with the same numbering as the editor. */
internal class LinePrefixes {
    /** Last number used at each indentation level of the current numbered list. */
    private val numbers = mutableMapOf<Int, Int>()

    /** Returns the indentation and marker of the next line, in document order. */
    fun next(block: String?, indent: Int, checked: Boolean): String {
        if (block != "ol") numbers.clear()
        val marker = when (block) {
            "ul" -> "•  "
            "cl" -> if (checked) "☑  " else "☐  "
            "ol" -> "${number(indent)}.  "
            "quote" -> "│  "
            else -> return ""
        }
        return INDENT.repeat(indent) + marker
    }

    /** Continues this level and restarts any deeper list that has just ended. */
    private fun number(indent: Int): Int {
        numbers.keys.removeAll { it > indent }
        return (numbers[indent] ?: 0).plus(1).also { numbers[indent] = it }
    }

    /** Width of one indentation level. */
    private companion object {
        /** Two em spaces, which scale with the widget's text size. */
        const val INDENT = "\u2003\u2003"
    }
}
