package com.gameshare.web;

import com.gameshare.entity.Page;
import com.gameshare.entity.Post;
import com.gameshare.entity.User;
import com.gameshare.service.PostService;
import com.gameshare.service.UserService;
import com.gameshare.util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(urlPatterns = "/user")
public class UserProfileServlet extends BaseServlet {
    private final UserService userService = new UserService();
    private final PostService postService = new PostService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User viewer = currentUser(req);
        long userId = ValidationUtil.parseLong(req.getParameter("id"), 0L);
        if (userId <= 0) {
            if (viewer == null) {
                flashError(req, "请先登录后再查看个人主页");
                redirect(req, resp, "/login");
                return;
            }
            userId = viewer.getId();
        }
        User profile = userService.getProfile(userId);
        boolean self = viewer != null && viewer.getId() == userId;
        boolean adminViewer = viewer != null && viewer.isAdmin();
        if (profile == null || (!profile.isActive() && !self && !adminViewer)) {
            flashError(req, "用户不存在或暂不可访问");
            redirect(req, resp, "/posts");
            return;
        }
        Page<Post> posts = postService.listByUser(userId, "APPROVED", 1, 6);
        req.setAttribute("profile", profile);
        req.setAttribute("profilePostsPage", posts);
        req.setAttribute("profileFollowerCount", userService.countFollowers(userId));
        req.setAttribute("profileFollowingCount", userService.countFollowing(userId));
        req.setAttribute("isSelfProfile", self);
        req.setAttribute("isFollowingProfile", viewer != null && !self
                && userService.isFollowing(viewer.getId(), userId));
        view(req, resp, "profile");
    }
}
