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

@WebServlet(urlPatterns = "/favorites")
public class FavoritesServlet extends BaseServlet {
    private static final int PAGE_SIZE = 6;
    private final PostService postService = new PostService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        User user = currentUser(req);
        int page = WebUtils.pageParam(req);
        Page<Post> pageResult = postService.listFavorites(user.getId(), page, PAGE_SIZE);
        setPagination(req, pageResult, req.getContextPath() + "/favorites?page=");
        view(req, resp, "favorites");
    }
}
