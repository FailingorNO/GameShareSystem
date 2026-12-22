package com.gameshare.util;

import org.junit.jupiter.api.Test;

import java.util.Arrays;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

class ValidationUtilTest {

    @Test
    void usernameAndEmailRules() {
        assertTrue(ValidationUtil.isValidUsername("player_01"));
        assertTrue(ValidationUtil.isValidUsername("abc"));
        assertFalse(ValidationUtil.isValidUsername("ab"));
        assertFalse(ValidationUtil.isValidUsername("中文昵称"));
        assertFalse(ValidationUtil.isValidUsername("has space"));
        assertFalse(ValidationUtil.isValidUsername("a".repeat(21)));
        assertTrue(ValidationUtil.isValidEmail("someone@example.com"));
        assertTrue(ValidationUtil.isValidEmail("a.b+tag@sub.example.cn"));
        assertFalse(ValidationUtil.isValidEmail("missing-at.example.com"));
        assertFalse(ValidationUtil.isValidEmail("bad@example"));
    }

    @Test
    void passwordRulesRejectTooShortOrBlankCharacters() {
        ValidationUtil.requirePassword("abc123");
        ValidationUtil.requirePassword("a".repeat(32));
        assertThrows(BizException.class, () -> ValidationUtil.requirePassword("12345"));
        assertThrows(BizException.class, () -> ValidationUtil.requirePassword("a".repeat(33)));
        assertThrows(BizException.class, () -> ValidationUtil.requirePassword("has space1"));
        assertThrows(BizException.class, () -> ValidationUtil.requirePassword(null));
    }

    @Test
    void tagsAreTrimmedDeduplicatedAndLimited() {
        List<String> tags = ValidationUtil.parseTags(" #星海边境, 新手攻略、星海边境\n开黑 ", 5, 20);
        assertEquals(Arrays.asList("星海边境", "新手攻略", "开黑"), tags);
        assertEquals(Collections.emptyList(), ValidationUtil.parseTags("  ", 5, 20));
        assertEquals(Collections.emptyList(), ValidationUtil.parseTags("#, ，", 5, 20));
        assertThrows(BizException.class, () -> ValidationUtil.parseTags("a,b,c,d,e,f", 5, 20));
        assertThrows(BizException.class, () -> ValidationUtil.parseTags("a".repeat(21), 5, 20));
        assertEquals("星海边境, 新手攻略", ValidationUtil.joinTags(tags.subList(0, 2)));
    }

    @Test
    void requireTextAndLikeEscaping() {
        assertEquals("标题", ValidationUtil.requireText("  标题  ", "标题", 2, 10));
        assertThrows(BizException.class, () -> ValidationUtil.requireText("x", "标题", 2, 10));
        assertThrows(BizException.class, () -> ValidationUtil.requireText("x".repeat(11), "标题", 2, 10));
        assertEquals("100\\%\\_done\\\\", ValidationUtil.escapeLike("100%_done\\"));
        assertEquals(5, ValidationUtil.parseInt("5", 1));
        assertEquals(1, ValidationUtil.parseInt("not-a-number", 1));
        assertEquals("这是一段…", ValidationUtil.truncate("这是一段需要被截断的文本", 4));
    }
}
