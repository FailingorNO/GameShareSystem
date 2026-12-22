package com.gameshare.web;

import com.gameshare.entity.CommentView;
import com.gameshare.entity.Page;
import com.gameshare.entity.Post;
import com.gameshare.entity.User;
import com.gameshare.service.CommentService;
import com.gameshare.service.PostService;
import com.gameshare.service.UserService;
import com.gameshare.util.BizException;
import com.gameshare.util.ValidationUtil;
import com.gameshare.util.WebUtils;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(urlPatterns = "/post")
public class PostDetailServlet extends BaseServlet {
    private static final int COMMENT_PAGE_SIZE = 10;
    private final PostService postService = new PostService();
    private final CommentService commentService = new CommentService();
    private final UserService userService = new UserService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        long postId = ValidationUtil.parseLong(req.getParameter("id"), 0L);
        if (postId <= 0) {
            flashError(req, "帖子不存在或链接有误");
            redirect(req, resp, "/posts");
            return;
        }
        User viewer = currentUser(req);
        long viewerId = viewer == null ? 0L : viewer.getId();
        boolean viewerIsAdmin = viewer != null && viewer.isAdmin();
        Post post;
        try {
            post = postService.getVisiblePost(postId, viewerId, viewerIsAdmin);
        } catch (BizException e) {
            flashError(req, e.getMessage());
            redirect(req, resp, "/posts");
            return;
        }
        if (post.isApproved() && post.getUserId() != viewerId) {
            postService.recordView(postId);
            post.setViewCount(post.getViewCount() + 1);
        }
        int commentPage = Math.max(1, ValidationUtil.parseInt(req.getParameter("commentPage"), 1));
        Page<CommentView> comments = commentService.listThreads(postId, viewerId, commentPage, COMMENT_PAGE_SIZE);
        req.setAttribute("post", post);
        req.setAttribute("isFollowingAuthor", viewer != null && viewer.getId() != post.getUserId()
                && userService.isFollowing(viewer.getId(), post.getUserId()));
        setPagination(req, comments, req.getContextPath() + "/post?id=" + postId + "&commentPage=");
        view(req, resp, "post-detail");
    }
}
