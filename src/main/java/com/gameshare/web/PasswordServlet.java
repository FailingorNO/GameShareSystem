package com.gameshare.web;

import com.gameshare.entity.User;
import com.gameshare.service.UserService;
import com.gameshare.util.BizException;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/** 登录后重置密码：验证当前密码；新密码生效后其他设备上的旧会话全部失效。 */
@WebServlet(urlPatterns = "/user/password")
public class PasswordServlet extends BaseServlet {
    private final UserService userService = new UserService();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        User user = currentUser(req);
        try {
            int newVersion = userService.changePassword(user.getId(), req.getParameter("currentPassword"),
                    req.getParameter("newPassword"), req.getParameter("confirmPassword"));
            HttpSession session = req.getSession(false);
            if (session != null) {
                session.setAttribute("authVersion", newVersion);
            }
            flashSuccess(req, "密码已重置，其他设备上的登录会话已失效。");
        } catch (BizException e) {
            flashError(req, e.getMessage());
        }
        redirect(req, resp, "/user/settings#security");
    }
}
