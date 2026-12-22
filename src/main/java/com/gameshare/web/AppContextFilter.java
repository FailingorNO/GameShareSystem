package com.gameshare.web;

import com.gameshare.entity.User;
import com.gameshare.service.ModerationService;
import com.gameshare.service.NotificationService;
import com.gameshare.service.PointsService;
import com.gameshare.service.UserService;
import com.gameshare.util.Csrf;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.time.Year;
import java.util.Locale;

/**
 * 请求上下文过滤器：UTF-8 编码、会话与 CSRF、当前登录用户（每次请求从数据库刷新
 * 状态与角色）、未读通知数、管理员待办数、Flash 消息和回跳地址。
 */
public class AppContextFilter implements Filter {
    private final UserService userService = new UserService();
    private final NotificationService notificationService = new NotificationService();
    private final PointsService pointsService = new PointsService();
    private final ModerationService moderationService = new ModerationService();

    @Override
    public void init(FilterConfig filterConfig) {
    }

    private boolean isStatic(String path) {
        return path.startsWith("/static/") || path.startsWith("/uploads/")
                || "/favicon.ico".equals(path) || "/static".equals(path) || "/uploads".equals(path);
    }

    private boolean isStateChanging(String method) {
        String m = method == null ? "" : method.toUpperCase(Locale.ROOT);
        return "POST".equals(m) || "PUT".equals(m) || "PATCH".equals(m) || "DELETE".equals(m);
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        String contextPath = req.getContextPath();
        String uri = req.getRequestURI();
        String path = uri.startsWith(contextPath) ? uri.substring(contextPath.length()) : uri;
        int semicolon = path.indexOf(';');
        if (semicolon >= 0) {
            path = path.substring(0, semicolon);
        }
        if (isStatic(path)) {
            chain.doFilter(request, response);
            return;
        }

        resp.setHeader("X-Content-Type-Options", "nosniff");
        resp.setHeader("X-Frame-Options", "SAMEORIGIN");
        resp.setHeader("Referrer-Policy", "strict-origin-when-cross-origin");

        HttpSession session = req.getSession(true);
        String token = Csrf.ensure(session);
        req.setAttribute("csrfToken", token);

        Object success = session.getAttribute("flashSuccess");
        if (success != null) {
            req.setAttribute("flashSuccess", success);
            session.removeAttribute("flashSuccess");
        }
        Object error = session.getAttribute("flashError");
        if (error != null) {
            req.setAttribute("flashError", error);
            session.removeAttribute("flashError");
        }
        req.setAttribute("currentYear", Year.now().getValue());

        Object uidAttr = session.getAttribute("loginUserId");
        if (uidAttr instanceof Long) {
            long uid = (Long) uidAttr;
            Object versionAttr = session.getAttribute("authVersion");
            int sessionVersion = versionAttr instanceof Integer ? (Integer) versionAttr : -1;
            User user = userService.loadCurrentUser(uid);
            if (user == null || !user.isActive() || user.getTokenVersion() != sessionVersion) {
                // 账号被停用、密码已重置或会话版本不一致：立即注销旧会话并提示重新登录。
                session.invalidate();
                HttpSession fresh = req.getSession(true);
                Csrf.ensure(fresh);
                fresh.setAttribute("flashError", "登录状态已失效，请重新登录");
                resp.sendRedirect(resp.encodeRedirectURL(contextPath + "/login"));
                return;
            }
            req.setAttribute("loginUser", user);
            req.setAttribute("unreadNotificationCount", notificationService.unreadCount(uid));
            req.setAttribute("checkedInToday", pointsService.hasCheckedInToday(uid));
            if (user.isAdmin()) {
                req.setAttribute("pendingModerationCount", moderationService.pendingModerationCount());
            }
        }

        String query = req.getQueryString();
        req.setAttribute("returnUrl", uri + (query == null || query.isEmpty() ? "" : "?" + query));

        if (isStateChanging(req.getMethod())) {
            String contentType = req.getContentType();
            boolean multipart = contentType != null
                    && contentType.toLowerCase(Locale.ROOT).startsWith("multipart/form-data");
            boolean multipartHandledByServlet = "/post/new".equals(path)
                    || "/post/edit".equals(path) || "/user/settings".equals(path);
            if (!(multipart && multipartHandledByServlet) && !Csrf.isValid(req)) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "表单安全校验失败，请刷新页面后重试");
                return;
            }
        }
        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
    }
}
