package com.gameshare.web;

import com.gameshare.entity.User;
import com.gameshare.service.ModerationService;
import com.gameshare.service.UserService;
import com.gameshare.util.BizException;
import com.gameshare.util.ValidationUtil;
import com.gameshare.util.WebUtils;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/** 管理后台：向全体或指定普通用户下发平台系统通知。 */
@WebServlet(urlPatterns = "/admin/notices")
public class AdminNoticesServlet extends BaseServlet {
    private final ModerationService moderationService = new ModerationService();
    private final UserService userService = new UserService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("normalUsers", userService.listActiveNormalUsers());
        req.setAttribute("recentLogs", moderationService.listRecentLogsByTarget("NOTICE", 12));
        view(req, resp, "admin/notices");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        User admin = currentUser(req);
        String target = WebUtils.safeReturnUrl(req, "/admin/notices");
        String mode = req.getParameter("recipientMode");
        Long targetUserId = WebUtils.longParamOrNull(req, "targetUserId");
        String title = req.getParameter("title");
        String content = req.getParameter("content");
        try {
            int count = moderationService.sendPlatformNotice(admin.getId(), mode, targetUserId, title, content);
            flashSuccess(req, "系统通知已发送给 " + count + " 位用户。");
        } catch (BizException e) {
            flashError(req, e.getMessage());
        }
        redirectUrl(req, resp, target);
    }
}
