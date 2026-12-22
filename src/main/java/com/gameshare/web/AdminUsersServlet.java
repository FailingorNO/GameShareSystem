package com.gameshare.web;

import com.gameshare.entity.Page;
import com.gameshare.entity.User;
import com.gameshare.service.UserService;
import com.gameshare.service.ModerationService;
import com.gameshare.util.BizException;
import com.gameshare.util.ValidationUtil;
import com.gameshare.util.WebUtils;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/** 管理后台：普通用户账号管理（启停用、封禁/解除评论权限）。 */
@WebServlet(urlPatterns = "/admin/users")
public class AdminUsersServlet extends BaseServlet {
    private static final int PAGE_SIZE = 8;
    private final UserService userService = new UserService();
    private final ModerationService moderationService = new ModerationService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String keyword = req.getParameter("q") == null ? "" : req.getParameter("q").trim();
        String status = req.getParameter("status") == null ? "ALL" : req.getParameter("status").trim().toUpperCase();
        if (!"ACTIVE".equals(status) && !"DISABLED".equals(status)) {
            status = "ALL";
        }
        int page = WebUtils.pageParam(req);
        Page<User> pageResult = userService.listNormalUsers(keyword, "ALL".equals(status) ? null : status,
                page, PAGE_SIZE);
        req.setAttribute("statusFilter", status);
        req.setAttribute("searchKeyword", keyword);
        setPagination(req, pageResult, req.getContextPath() + "/admin/users?status=" + status
                + "&q=" + WebUtils.encode(keyword) + "&page=");
        view(req, resp, "admin/users");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        User admin = currentUser(req);
        String target = WebUtils.safeReturnUrl(req, "/admin/users");
        long targetUserId = ValidationUtil.parseLong(req.getParameter("targetUserId"), 0L);
        String action = req.getParameter("action") == null ? "" : req.getParameter("action");
        if (targetUserId <= 0) {
            flashError(req, "目标用户不存在或参数有误");
            redirectUrl(req, resp, target);
            return;
        }
        try {
            if ("disable".equals(action)) {
                moderationService.setUserStatus(admin.getId(), targetUserId, "DISABLE");
                flashSuccess(req, "账号已停用，该用户的所有登录会话已失效。");
            } else if ("enable".equals(action)) {
                moderationService.setUserStatus(admin.getId(), targetUserId, "ENABLE");
                flashSuccess(req, "账号已恢复正常，已向该用户发送通知。");
            } else if ("banComment".equals(action)) {
                int days = ValidationUtil.parseInt(req.getParameter("days"), 0);
                if (days < 1) {
                    throw new BizException("请输入 1 - 365 天的封禁天数");
                }
                moderationService.updateCommentBanByAdmin(admin.getId(), targetUserId, days);
                flashSuccess(req, "已封禁该用户的评论权限 " + days + " 天，并发送通知。");
            } else if ("unbanComment".equals(action)) {
                moderationService.updateCommentBanByAdmin(admin.getId(), targetUserId, 0);
                flashSuccess(req, "已解除该用户的评论权限封禁，并发送通知。");
            } else {
                throw new BizException("无效的账号管理操作");
            }
        } catch (BizException e) {
            flashError(req, e.getMessage());
        }
        redirectUrl(req, resp, target);
    }
}
