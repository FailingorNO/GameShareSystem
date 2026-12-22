package com.gameshare.web;

import com.gameshare.entity.Page;
import com.gameshare.entity.Post;
import com.gameshare.entity.User;
import com.gameshare.service.PostService;
import com.gameshare.util.BizException;
import com.gameshare.util.ValidationUtil;
import com.gameshare.util.WebUtils;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/** 管理后台：帖子审核队列与通过/驳回操作。 */
@WebServlet(urlPatterns = "/admin/posts")
public class AdminPostsServlet extends BaseServlet {
    private static final int PAGE_SIZE = 6;
    private final PostService postService = new PostService();

    private String normalizeStatus(String raw) {
        if (raw == null) {
            return "PENDING";
        }
        String s = raw.trim().toUpperCase();
        return ("ALL".equals(s) || "APPROVED".equals(s) || "REJECTED".equals(s) || "PENDING".equals(s)) ? s : "PENDING";
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String status = normalizeStatus(req.getParameter("status"));
        String keyword = req.getParameter("q") == null ? "" : req.getParameter("q").trim();
        int page = WebUtils.pageParam(req);
        Page<Post> pageResult = postService.listForAdmin(status, keyword, page, PAGE_SIZE);
        req.setAttribute("statusFilter", status);
        req.setAttribute("searchKeyword", keyword);
        String prefix = req.getContextPath() + "/admin/posts?status=" + status + "&q="
                + WebUtils.encode(keyword) + "&page=";
        setPagination(req, pageResult, prefix);
        view(req, resp, "admin/posts");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        User admin = currentUser(req);
        long postId = ValidationUtil.parseLong(req.getParameter("postId"), 0L);
        String decision = req.getParameter("decision");
        String reason = req.getParameter("reason");
        String target = WebUtils.safeReturnUrl(req, "/admin/posts?status=PENDING");
        if (postId <= 0) {
            flashError(req, "帖子不存在或参数有误");
            redirectUrl(req, resp, target);
            return;
        }
        try {
            moderationServiceReview(admin, postId, decision, reason);
            flashSuccess(req, "APPROVE".equalsIgnoreCase(decision) ? "帖子已通过审核并公开展示，已通知作者。"
                    : "帖子已驳回，驳回原因已通知作者。");
        } catch (BizException e) {
            flashError(req, e.getMessage());
        }
        redirectUrl(req, resp, target);
    }

    private final com.gameshare.service.ModerationService moderationService = new com.gameshare.service.ModerationService();

    private void moderationServiceReview(User admin, long postId, String decision, String reason) {
        moderationService.reviewPost(admin.getId(), postId, decision, reason);
    }
}
