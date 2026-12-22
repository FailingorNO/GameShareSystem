package com.gameshare.util;

import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import java.util.regex.Pattern;

/** 表单校验与文本处理工具，供 Service/Servlet 共用。 */
public final class ValidationUtil {
    private static final Pattern USERNAME = Pattern.compile("^[A-Za-z0-9_]{3,20}$");
    private static final Pattern EMAIL = Pattern.compile("^[A-Za-z0-9._%+\\-]+@[A-Za-z0-9.\\-]+\\.[A-Za-z]{2,}$");

    private ValidationUtil() {
    }

    public static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    public static boolean isValidUsername(String username) {
        return username != null && USERNAME.matcher(username).matches();
    }

    public static boolean isValidEmail(String email) {
        return email != null && email.length() <= 120 && EMAIL.matcher(email).matches();
    }

    public static String requireText(String value, String label, int min, int max) {
        String v = trim(value);
        if (v.length() < min || v.length() > max) {
            throw new BizException(label + "长度需在 " + min + " - " + max + " 个字符之间");
        }
        return v;
    }

    public static void requirePassword(String password) {
        if (password == null || password.length() < 6 || password.length() > 32) {
            throw new BizException("密码长度需在 6 - 32 位之间");
        }
        if (password.contains(" ") || password.contains("\t") || password.contains("\n")) {
            throw new BizException("密码不能包含空白字符");
        }
    }

    /**
     * 解析逗号/中文逗号/顿号/换行分隔的标签，去除前导 #，去重，限制数量与单个长度。
     */
    public static List<String> parseTags(String raw, int maxCount, int maxLength) {
        String text = raw == null ? "" : raw.trim();
        if (text.isEmpty()) {
            return new ArrayList<>();
        }
        String[] parts = text.split("[,，、\\n\\r]+");
        Set<String> tags = new LinkedHashSet<>();
        for (String part : parts) {
            String tag = part.trim();
            while (tag.startsWith("#")) {
                tag = tag.substring(1).trim();
            }
            tag = tag.replaceAll("\\s+", " ");
            if (tag.isEmpty()) {
                continue;
            }
            if (tag.length() > maxLength) {
                throw new BizException("单个标签最多 " + maxLength + " 个字符：" + tag);
            }
            tags.add(tag);
        }
        if (tags.size() > maxCount) {
            throw new BizException("最多添加 " + maxCount + " 个标签");
        }
        return new ArrayList<>(tags);
    }

    public static String joinTags(List<String> tags) {
        return tags == null ? "" : String.join(", ", tags);
    }

    /** 用于 LIKE 查询，转义通配符，避免用户输入 %、_ 改变匹配语义。 */
    public static String escapeLike(String keyword) {
        if (keyword == null) {
            return "";
        }
        return keyword.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
    }

    public static int parseInt(String value, int defaultValue) {
        try {
            return Integer.parseInt(trim(value));
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    public static long parseLong(String value, long defaultValue) {
        try {
            return Long.parseLong(trim(value));
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    public static String truncate(String text, int max) {
        if (text == null) {
            return "";
        }
        String oneLine = text.replaceAll("\\s+", " ").trim();
        return oneLine.length() <= max ? oneLine : oneLine.substring(0, max) + "…";
    }
}
