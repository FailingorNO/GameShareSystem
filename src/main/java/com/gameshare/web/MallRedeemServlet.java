package com.gameshare.web;

import com.gameshare.entity.MallOrder;
import com.gameshare.entity.User;
import com.gameshare.service.MallService;
import com.gameshare.util.BizException;
import com.gameshare.util.ValidationUtil;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(urlPatterns = "/mall/redeem")
public class MallRedeemServlet extends BaseServlet {
    private final MallService mallService = new MallService();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        User user = currentUser(req);
        long productId = ValidationUtil.parseLong(req.getParameter("productId"), 0L);
        if (productId <= 0) {
            flashError(req, "商品不存在或链接有误");
            redirect(req, resp, "/mall");
            return;
        }
        try {
            MallOrder order = mallService.redeem(user.getId(), productId);
            flashSuccess(req, "兑换成功！订单号 " + order.getOrderNo() + "，已消耗 "
                    + order.getTotalPoints() + " 积分。装扮已放入“我的装扮”，现在就去佩戴吧。");
            redirect(req, resp, "/wardrobe?redeemed=1");
        } catch (BizException e) {
            flashError(req, e.getMessage());
            redirect(req, resp, "/mall");
        }
    }
}
