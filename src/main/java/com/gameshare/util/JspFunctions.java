package com.gameshare.util;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/** 在 JSP 中通过 EL 函数调用的格式化工具（见 WEB-INF/tld/gameshare-functions.tld）。 */
public final class JspFunctions {
    private JspFunctions() {
    }

    public static String formatDateTime(LocalDateTime value, String pattern) {
        if (value == null) {
            return "";
        }
        return value.format(DateTimeFormatter.ofPattern(pattern));
    }

    public static String excerpt(String value, int maxLength) {
        return ValidationUtil.truncate(value, maxLength);
    }
}
