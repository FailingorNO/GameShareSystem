package com.gameshare.web;

import com.gameshare.entity.User;
import com.gameshare.service.ModerationService;
import com.gameshare.util.BizException;
import com.gameshare.util.ValidationUtil;
import com.gameshare.util.WebUtils;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/** 管理后台：被举报评论复核，可扣积分、封禁评论权限，或反馈未发现不良言行。 */
@WebServlet(urlPatterns = "/admin/reports")
public class AdminReportsServlet extends BaseServlet {
    private final ModerationService moderationService = new ModerationService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("pendingReports", moderationService.listPendingReportedComments());
        req.setAttribute("resolvedLogs", moderationService.listRecentLogsByTarget("COMMENT", 12));
        view(req, resp, "admin/reports");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        User admin = currentUser(req);
        String target = WebUtils.safeReturnUrl(req, "/admin/reports");
        long commentId = ValidationUtil.parseLong(req.getParameter("commentId"), 0L);
        String action = req.getParameter("action");
        int penaltyPoints = ValidationUtil.parseInt(req.getParameter("penaltyPoints"), 0);
        int banDays = ValidationUtil.parseInt(req.getParameter("banDays"), 0);
        String note = req.getParameter("note");
        if (commentId <= 0) {
            flashError(req, "评论不存在或参数有误");
            redirectUrl(req, resp, target);
            return;
        }
        try {
            moderationService.resolveReport(admin.getId(), commentId, action, penaltyPoints, banDays, note);
            if ("DEDUCT".equalsIgnoreCase(action)) {
                flashSuccess(req, "已处理：评论已移除并扣除违规用户积分，处理结果已通知评论作者和举报人。");
            } else if ("BAN".equalsIgnoreCase(action)) {
                flashSuccess(req, "已处理：评论已移除并封禁评论权限，处理结果已通知评论作者和举报人。");
            } else {
                flashSuccess(req, "已处理：未发现不良言行，评论保持正常展示，已将反馈通知评论作者和举报人。");
            }
        } catch (BizException e) {
            flashError(req, e.getMessage());
        }
        redirectUrl(req, resp, target);
    }
}
