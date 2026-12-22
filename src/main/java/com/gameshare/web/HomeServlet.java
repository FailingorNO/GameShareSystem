package com.gameshare.web;

import com.gameshare.entity.Post;
import com.gameshare.service.CategoryService;
import com.gameshare.service.ModerationService;
import com.gameshare.service.PointsService;
import com.gameshare.service.PostService;
import com.gameshare.service.UserService;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

@WebServlet(urlPatterns = "/home")
public class HomeServlet extends BaseServlet {
    private final PostService postService = new PostService();
    private final CategoryService categoryService = new CategoryService();
    private final ModerationService moderationService = new ModerationService();
    private final UserService userService = new UserService();
    private final PointsService pointsService = new PointsService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Post> featured = postService.listFeatured(3);
        Set<Long> featuredIds = new HashSet<>();
        for (Post p : featured) {
            featuredIds.add(p.getId());
        }
        List<Post> latest = new ArrayList<>();
        for (Post p : postService.listPublic(null, null, "latest", 1, 9).getItems()) {
            if (!featuredIds.contains(p.getId())) {
                latest.add(p);
                if (latest.size() >= 4) {
                    break;
                }
            }
        }
        req.setAttribute("featuredPosts", featured);
        req.setAttribute("latestPosts", latest);
        req.setAttribute("categories", categoryService.listWithPublicPostCounts());
        req.setAttribute("siteStats", moderationService.stats());
        req.setAttribute("topPlayers", userService.topPlayers(4));
        req.setAttribute("pointsRules", pointsService.listRules(true));
        view(req, resp, "home");
    }
}
