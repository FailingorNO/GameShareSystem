package com.gameshare.web;

import com.gameshare.entity.User;
import com.gameshare.service.PostService;
import com.gameshare.util.BizException;
import com.gameshare.util.ValidationUtil;
import com.gameshare.util.WebUtils;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/** 帖子写操作：点赞、收藏、删除（仅 POST）。 */
@WebServlet(urlPatterns = {"/post/like", "/post/favorite", "/post/delete"})
public class PostActionServlet extends BaseServlet {
    private final PostService postService = new PostService();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        User user = currentUser(req);
        String path = req.getServletPath();
        long postId = ValidationUtil.parseLong(req.getParameter("postId"), 0L);
        if (postId <= 0) {
            flashError(req, "帖子不存在或链接有误");
            redirect(req, resp, "/posts");
            return;
        }
        if ("/post/delete".equals(path)) {
            try {
                postService.deletePost(user.getId(), postId);
                flashSuccess(req, "帖子已删除");
                redirect(req, resp, "/my/posts");
            } catch (BizException e) {
                flashError(req, e.getMessage());
                redirectUrl(req, resp, WebUtils.safeReturnUrl(req, "/my/posts"));
            }
            return;
        }
        String fallback = "/post?id=" + postId;
        String target = WebUtils.safeReturnUrl(req, fallback);
        try {
            if ("/post/like".equals(path)) {
                PostService.LikeOutcome outcome = postService.toggleLike(user.getId(), postId);
                flashSuccess(req, outcome.getMessage());
            } else if ("/post/favorite".equals(path)) {
                PostService.FavoriteOutcome outcome = postService.toggleFavorite(user.getId(), postId);
                flashSuccess(req, outcome.getMessage());
            } else {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
        } catch (BizException e) {
            flashError(req, e.getMessage());
        }
        redirectUrl(req, resp, target);
    }
}
