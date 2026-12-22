package com.gameshare.web;

import com.gameshare.entity.Page;
import com.gameshare.entity.Post;
import com.gameshare.entity.User;
import com.gameshare.service.PostService;
import com.gameshare.util.WebUtils;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(urlPatterns = "/my/posts")
public class MyPostsServlet extends BaseServlet {
    private static final int PAGE_SIZE = 6;
    private final PostService postService = new PostService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        User user = currentUser(req);
        String status = req.getParameter("status") == null ? "ALL" : req.getParameter("status").trim().toUpperCase();
        if (!"ALL".equals(status) && !"PENDING".equals(status)
                && !"APPROVED".equals(status) && !"REJECTED".equals(status)) {
            status = "ALL";
        }
        int page = WebUtils.pageParam(req);
        Page<Post> pageResult = postService.listByUser(user.getId(), status, page, PAGE_SIZE);
        req.setAttribute("statusFilter", status);
        req.setAttribute("countAll", postService.countUserPosts(user.getId(), "ALL"));
        req.setAttribute("countPending", postService.countUserPosts(user.getId(), "PENDING"));
        req.setAttribute("countApproved", postService.countUserPosts(user.getId(), "APPROVED"));
        req.setAttribute("countRejected", postService.countUserPosts(user.getId(), "REJECTED"));
        setPagination(req, pageResult, req.getContextPath() + "/my/posts?status=" + status + "&page=");
        view(req, resp, "my-posts");
    }
}
