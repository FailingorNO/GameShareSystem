package com.gameshare.web;

import com.gameshare.entity.User;
import com.gameshare.service.MallService;
import com.gameshare.util.BizException;
import com.gameshare.util.WebUtils;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(urlPatterns = {"/wardrobe", "/wardrobe/equip"})
public class WardrobeServlet extends BaseServlet {
    private final MallService mallService = new MallService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        if (!"/wardrobe".equals(req.getServletPath())) {
            redirect(req, resp, "/wardrobe");
            return;
        }
        User user = currentUser(req);
        req.setAttribute("ownedDecorations", mallService.listOwned(user.getId()));
        view(req, resp, "wardrobe");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        if (!"/wardrobe/equip".equals(req.getServletPath())) {
            redirect(req, resp, "/wardrobe");
            return;
        }
        User user = currentUser(req);
        Long decorationId = WebUtils.longParamOrNull(req, "decorationId");
        String action = req.getParameter("action") == null ? "equip" : req.getParameter("action");
        if (decorationId == null) {
            flashError(req, "装扮不存在或链接有误");
            redirect(req, resp, "/wardrobe");
            return;
        }
        try {
            if ("unequip".equals(action)) {
                mallService.unequip(user.getId(), decorationId);
                flashSuccess(req, "已卸下该装扮");
            } else {
                mallService.equip(user.getId(), decorationId);
                flashSuccess(req, "装扮已佩戴，现在会显示在你的昵称旁和帖子中");
            }
        } catch (BizException e) {
            flashError(req, e.getMessage());
        }
        redirect(req, resp, "/wardrobe");
    }
}
