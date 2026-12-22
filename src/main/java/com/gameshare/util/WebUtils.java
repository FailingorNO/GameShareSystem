package com.gameshare.util;

import javax.servlet.http.HttpServletRequest;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

public final class WebUtils {
    private WebUtils() {
    }

    public static String encode(String value) {
        return URLEncoder.encode(value == null ? "" : value, StandardCharsets.UTF_8);
    }

    public static int pageParam(HttpServletRequest request) {
        return Math.max(1, ValidationUtil.parseInt(request.getParameter("page"), 1));
    }

    public static long longParam(HttpServletRequest request, String name, long defaultValue) {
        return ValidationUtil.parseLong(request.getParameter(name), defaultValue);
    }

    public static Long longParamOrNull(HttpServletRequest request, String name) {
        long value = ValidationUtil.parseLong(request.getParameter(name), 0L);
        return value > 0 ? value : null;
    }

    /** 只接受本站路径作为登录后/写操作后的回跳地址，防止开放重定向。 */
    public static String safeReturnUrl(HttpServletRequest request, String fallbackPath) {
        String contextPath = request.getContextPath();
        String fallback = contextPath + fallbackPath;
        String candidate = request.getParameter("returnUrl");
        if (candidate == null) {
            return fallback;
        }
        candidate = candidate.trim();
        if (candidate.contains("\r") || candidate.contains("\n") || candidate.contains("\\")) {
            return fallback;
        }
        if (contextPath.isEmpty()) {
            return (candidate.startsWith("/") && !candidate.startsWith("//")) ? candidate : fallback;
        }
        return (candidate.equals(contextPath) || candidate.startsWith(contextPath + "/")) ? candidate : fallback;
    }

    /** 校验存储在通知里的站内相对链接，返回不含 contextPath 的路径。 */
    public static String safeInternalPath(String link) {
        if (link == null) {
            return null;
        }
        String s = link.trim();
        if (!s.startsWith("/") || s.startsWith("//") || s.contains("\r") || s.contains("\n") || s.contains("\\")) {
            return null;
        }
        return s;
    }
}
