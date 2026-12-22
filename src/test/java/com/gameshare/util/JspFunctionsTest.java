package com.gameshare.util;

import org.junit.jupiter.api.Test;

import java.time.LocalDateTime;

import static org.junit.jupiter.api.Assertions.assertEquals;

class JspFunctionsTest {

    @Test
    void formatsDateTimesForJsp() {
        LocalDateTime time = LocalDateTime.of(2026, 12, 21, 21, 30, 5);
        assertEquals("2026-12-21 21:30", JspFunctions.formatDateTime(time, "yyyy-MM-dd HH:mm"));
        assertEquals("", JspFunctions.formatDateTime(null, "yyyy-MM-dd"));
    }

    @Test
    void excerptsAreSingleLineAndBounded() {
        assertEquals("hello world", JspFunctions.excerpt("  hello\n   world  ", 20));
        assertEquals("12345…", JspFunctions.excerpt("123456789", 5));
        assertEquals("", JspFunctions.excerpt(null, 10));
    }
}
