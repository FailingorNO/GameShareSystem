package com.gameshare.web;

import com.gameshare.entity.MallOrder;
import com.gameshare.entity.Page;
import com.gameshare.entity.User;
import com.gameshare.service.MallService;
import com.gameshare.util.WebUtils;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(urlPatterns = "/mall/orders")
public class OrdersServlet extends BaseServlet {
    private static final int PAGE_SIZE = 8;
    private final MallService mallService = new MallService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        User user = currentUser(req);
        int page = WebUtils.pageParam(req);
        Page<MallOrder> pageResult = mallService.listOrders(user.getId(), page, PAGE_SIZE);
        setPagination(req, pageResult, req.getContextPath() + "/mall/orders?page=");
        view(req, resp, "orders");
    }
}
