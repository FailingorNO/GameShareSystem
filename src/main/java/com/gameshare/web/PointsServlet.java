package com.gameshare.web;

import com.gameshare.entity.PointsLedger;
import com.gameshare.entity.User;
import com.gameshare.service.PointsService;
import com.gameshare.util.BizException;
import com.gameshare.util.WebUtils;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(urlPatterns = {"/points", "/points/checkin"})
public class PointsServlet extends BaseServlet {
    private static final int LEDGER_PAGE_SIZE = 10;
    private final PointsService pointsService = new PointsService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        if (!"/points".equals(req.getServletPath())) {
            redirect(req, resp, "/points");
            return;
        }
        User user = currentUser(req);
        int page = WebUtils.pageParam(req);
        req.setAttribute("rules", pointsService.listRules(false));
        req.setAttribute("checkinCountThisMonth", pointsService.countCheckinsThisMonth(user.getId()));
        setPagination(req, pointsService.listLedgers(user.getId(), page, LEDGER_PAGE_SIZE),
                req.getContextPath() + "/points?page=");
        view(req, resp, "points");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        User user = currentUser(req);
        if ("/points/checkin".equals(req.getServletPath())) {
            try {
                int points = pointsService.checkIn(user.getId());
                flashSuccess(req, "签到成功！获得 " + points + " 积分，已记入积分流水。");
            } catch (BizException e) {
                flashError(req, e.getMessage());
            }
        }
        redirect(req, resp, "/points");
    }
}
