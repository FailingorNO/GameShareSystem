package com.gameshare.web;

import com.gameshare.service.ModerationService;
import com.gameshare.service.PostService;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(urlPatterns = {"/admin", "/admin/home"})
public class AdminDashboardServlet extends BaseServlet {
    private final ModerationService moderationService = new ModerationService();
    private final PostService postService = new PostService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("stats", moderationService.stats());
        req.setAttribute("pendingPosts", postService.listForAdmin("PENDING", null, 1, 5).getItems());
        req.setAttribute("pendingReports", moderationService.listPendingReportedComments());
        req.setAttribute("recentLogs", moderationService.listRecentLogs(8));
        view(req, resp, "admin/dashboard");
    }
}
