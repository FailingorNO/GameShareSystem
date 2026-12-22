package com.gameshare.web;

import com.gameshare.entity.User;
import com.gameshare.service.CommentService;
import com.gameshare.util.BizException;
import com.gameshare.util.ValidationUtil;
import com.gameshare.util.WebUtils;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/** 评论写操作：发表/回复、评论点赞、举报评论（仅 POST）。 */
@WebServlet(urlPatterns = {"/comment/add", "/comment/like", "/comment/report"})
public class CommentServlet extends BaseServlet {
    private final CommentService commentService = new CommentService();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        User user = currentUser(req);
        String path = req.getServletPath();
        if ("/comment/add".equals(path)) {
            handleAdd(req, resp, user);
        } else if ("/comment/like".equals(path)) {
            handleLike(req, resp, user);
        } else if ("/comment/report".equals(path)) {
            handleReport(req, resp, user);
        } else {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    private void handleAdd(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        long postId = ValidationUtil.parseLong(req.getParameter("postId"), 0L);
        if (postId <= 0) {
            flashError(req, "帖子不存在或链接有误");
            redirect(req, resp, "/posts");
            return;
        }
        int currentPage = Math.max(1, ValidationUtil.parseInt(req.getParameter("commentPage"), 1));
        Long parentId = WebUtils.longParamOrNull(req, "parentId");
        String content = req.getParameter("content");
        try {
            long id = commentService.addComment(user.getId(), postId, content, parentId);
            flashSuccess(req, parentId == null ? "评论发布成功" : "回复发布成功");
            int targetPage = parentId == null ? 999999 : currentPage;
            redirect(req, resp, "/post?id=" + postId + "&commentPage=" + targetPage + "#comment-" + id);
        } catch (BizException e) {
            flashError(req, e.getMessage());
            redirect(req, resp, "/post?id=" + postId + "&commentPage=" + currentPage + "#comments");
        }
    }

    private void handleLike(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        String target = WebUtils.safeReturnUrl(req, "/posts");
        long commentId = ValidationUtil.parseLong(req.getParameter("commentId"), 0L);
        if (commentId <= 0) {
            flashError(req, "评论不存在或链接有误");
            redirectUrl(req, resp, target);
            return;
        }
        try {
            commentService.toggleLike(user.getId(), commentId);
            flashSuccess(req, "评论点赞状态已更新");
        } catch (BizException e) {
            flashError(req, e.getMessage());
        }
        redirectUrl(req, resp, target);
    }

    private void handleReport(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        String target = WebUtils.safeReturnUrl(req, "/posts");
        long commentId = ValidationUtil.parseLong(req.getParameter("commentId"), 0L);
        if (commentId <= 0) {
            flashError(req, "评论不存在或链接有误");
            redirectUrl(req, resp, target);
            return;
        }
        try {
            commentService.reportComment(user.getId(), commentId,
                    req.getParameter("reasonCode"), req.getParameter("detail"));
            flashSuccess(req, "举报已提交，管理员会尽快核实并反馈处理结果。");
        } catch (BizException e) {
            flashError(req, e.getMessage());
        }
        redirectUrl(req, resp, target);
    }
}
