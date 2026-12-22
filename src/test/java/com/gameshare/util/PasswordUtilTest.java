package com.gameshare.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

class PasswordUtilTest {

    @Test
    void hashUsesRandomSaltAndVerifiesCorrectPassword() {
        String first = PasswordUtil.hash("Smoke@123456");
        String second = PasswordUtil.hash("Smoke@123456");
        assertTrue(first.startsWith("pbkdf2$120000$"));
        assertNotEquals(first, second, "两次哈希应使用不同随机盐");
        assertTrue(PasswordUtil.verify("Smoke@123456", first));
        assertTrue(PasswordUtil.verify("Smoke@123456", second));
        assertFalse(PasswordUtil.verify("Smoke@654321", first));
        assertFalse(PasswordUtil.verify("", first));
        assertFalse(PasswordUtil.verify(null, first));
    }

    @Test
    void malformedHashNeverAuthenticates() {
        assertFalse(PasswordUtil.verify("anything", null));
        assertFalse(PasswordUtil.verify("anything", ""));
        assertFalse(PasswordUtil.verify("anything", "not-a-hash"));
        assertFalse(PasswordUtil.verify("anything", "pbkdf2$bad$c2FsdA==$aGFzaA=="));
        assertFalse(PasswordUtil.verify("anything", "bcrypt$120000$c2FsdA==$aGFzaA=="));
    }
}
