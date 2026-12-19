package fr.skyost.thinkdumb

import org.junit.Assert.assertEquals
import org.junit.Test

/** Checks the plain text markers shown by the launcher. */
class LinePrefixesTest {
    /** Fresh numbering for each document. */
    private val prefixes = LinePrefixes()

    /** Shortens consecutive numbered lines to their visible markers. */
    private fun numbered(vararg indents: Int) = indents.map { prefixes.next("ol", it, false).trim() }

    /** Nested lists restart, and their parent continues afterwards. */
    @Test
    fun numbersFollowTheEditor() {
        assertEquals(listOf("1.", "2.", "1.", "2.", "3.", "1."), numbered(0, 0, 1, 1, 0, 1))
    }

    /** Any other line ends the list. */
    @Test
    fun anotherBlockRestartsNumbering() {
        numbered(0, 0)
        assertEquals("", prefixes.next(null, 0, false))
        assertEquals(listOf("1."), numbered(0))
    }

    /** Bullets, boxes and quotes keep distinct markers. */
    @Test
    fun blocksKeepTheirMarkers() {
        assertEquals("•  ", prefixes.next("ul", 0, false))
        assertEquals("☐  ", prefixes.next("cl", 0, false))
        assertEquals("☑  ", prefixes.next("cl", 0, true))
        assertEquals("│  ", prefixes.next("quote", 0, false))
    }

    /** Tab indentation is visible for every kind of list. */
    @Test
    fun indentationPrecedesTheMarker() {
        assertEquals("\u2003\u2003\u2003\u2003•  ", prefixes.next("ul", 2, false))
    }
}
