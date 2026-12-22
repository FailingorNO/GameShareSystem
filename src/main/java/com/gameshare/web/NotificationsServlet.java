package com.gameshare.web;

import com.gameshare.entity.Notification;
import com.gameshare.entity.Page;
import com.gameshare.entity.User;
import com.gameshare.service.NotificationService;
import com.gameshare.util.BizException;
import com.gameshare.util.ValidationUtil;
import com.gameshare.util.WebUtils;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(urlPatterns = {"/notifications", "/notifications/open"})
public class NotificationsServlet extends BaseServlet {
    private static final int PAGE_SIZE = 8;
    private final NotificationService notificationService = new NotificationService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        User user = currentUser(req);
        if ("/notifications/open".equals(req.getServletPath())) {
            long id = ValidationUtil.parseLong(req.getParameter("id"), 0L);
            if (id <= 0) {
                redirect(req, resp, "/notifications");
                return;
            }
            try {
                Notification n = notificationService.open(user.getId(), id);
                String link = WebUtils.safeInternalPath(n.getLinkUrl());
                if (link == null) {
                    redirect(req, resp, "/notifications");
                } else {
                    redirectUrl(req, resp, req.getContextPath() + link);
                }
            } catch (BizException e) {
                flashError(req, e.getMessage());
                redirect(req, resp, "/notifications");
            }
            return;
        }
        String category = req.getParameter("category") == null ? "ALL" : req.getParameter("category").trim().toUpperCase();
        if (!"SYSTEM".equals(category) && !"INTERACTION".equals(category)) {
            category = "ALL";
        }
        String filter = "unread".equals(req.getParameter("filter")) ? "unread" : "all";
        boolean unreadOnly = "unread".equals(filter);
        int page = WebUtils.pageParam(req);
        String queryCategory = "ALL".equals(category) ? "" : category;
        Page<Notification> pageResult = notificationService.list(user.getId(), queryCategory, unreadOnly, page, PAGE_SIZE);
        req.setAttribute("categoryFilter", category);
        req.setAttribute("readFilter", filter);
        setPagination(req, pageResult, req.getContextPath() + "/notifications?category="
                + category + "&filter=" + filter + "&page=");
        view(req, resp, "notifications");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        User user = currentUser(req);
        String action = req.getParameter("action");
        if ("readAll".equals(action)) {
            int count = notificationService.markAllRead(user.getId());
            flashSuccess(req, count > 0 ? "已将 " + count + " 条通知标为已读" : "没有未读通知");
        }
        redirectUrl(req, resp, WebUtils.safeReturnUrl(req, "/notifications"));
    }
}
