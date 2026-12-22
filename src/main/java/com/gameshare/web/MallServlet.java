package com.gameshare.web;

import com.gameshare.entity.User;
import com.gameshare.service.MallService;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(urlPatterns = "/mall")
public class MallServlet extends BaseServlet {
    private final MallService mallService = new MallService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        User user = currentUser(req);
        String type = req.getParameter("type");
        if (!"TITLE".equals(type) && !"BADGE".equals(type)) {
            type = null;
        }
        req.setAttribute("typeFilter", type == null ? "ALL" : type);
        req.setAttribute("products", mallService.listProducts(user.getId(), type));
        req.setAttribute("ownedCount", mallService.listOwned(user.getId()).size());
        view(req, resp, "mall");
    }
}
