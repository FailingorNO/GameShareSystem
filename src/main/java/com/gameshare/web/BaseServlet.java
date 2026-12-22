package com.gameshare.web;

import com.gameshare.entity.Page;
import com.gameshare.entity.User;
import com.gameshare.util.Csrf;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/** 控制器基类：封装 JSP 转发、重定向、Flash 消息、登录与 CSRF 检查。 */
public abstract class BaseServlet extends HttpServlet {

    protected void view(HttpServletRequest req, HttpServletResponse resp, String viewName)
            throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/views/" + viewName + ".jsp").forward(req, resp);
    }

    /** 站内相对路径，自动补齐 contextPath。 */
    protected void redirect(HttpServletRequest req, HttpServletResponse resp, String path) throws IOException {
        resp.sendRedirect(resp.encodeRedirectURL(req.getContextPath() + path));
    }

    /** 已是带 contextPath 的站内 URL。 */
    protected void redirectUrl(HttpServletRequest req, HttpServletResponse resp, String url) throws IOException {
        resp.sendRedirect(resp.encodeRedirectURL(url));
    }

    public static void flashSuccess(HttpServletRequest req, String message) {
        req.getSession(true).setAttribute("flashSuccess", message);
    }

    public static void flashError(HttpServletRequest req, String message) {
        req.getSession(true).setAttribute("flashError", message);
    }

    protected User currentUser(HttpServletRequest req) {
        return (User) req.getAttribute("loginUser");
    }

    protected boolean requireLogin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        if (currentUser(req) == null) {
            flashError(req, "请先登录后再继续操作");
            redirect(req, resp, "/login");
            return false;
        }
        return true;
    }

    /** multipart 请求不会被过滤器提前校验 CSRF，控制器解析表单后调用此方法。 */
    protected boolean ensureCsrf(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        if (!Csrf.isValid(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "表单安全校验失败，请刷新页面后重试");
            return false;
        }
        return true;
    }

    protected void setPagination(HttpServletRequest req, Page<?> page, String hrefPrefix) {
        req.setAttribute("pageResult", page);
        req.setAttribute("pageHrefPrefix", hrefPrefix);
    }
}
