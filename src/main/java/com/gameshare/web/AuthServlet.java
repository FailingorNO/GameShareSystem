package com.gameshare.web;

import com.gameshare.entity.User;
import com.gameshare.service.UserService;
import com.gameshare.util.BizException;
import com.gameshare.util.Csrf;
import com.gameshare.util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/** 注册、登录、注销。登录成功后重建会话（防会话固定），首次登录奖励经 Service 发放。 */
@WebServlet(urlPatterns = {"/login", "/register", "/logout"})
public class AuthServlet extends BaseServlet {
    private final UserService userService = new UserService();

    private String safeNext(HttpServletRequest req, String candidate) {
        String ctx = req.getContextPath();
        String home = ctx + "/home";
        if (candidate == null) {
            return home;
        }
        candidate = candidate.trim();
        if (candidate.contains("\r") || candidate.contains("\n") || candidate.contains("\\")) {
            return home;
        }
        if (ctx.isEmpty()) {
            return (candidate.startsWith("/") && !candidate.startsWith("//")) ? candidate : home;
        }
        return (candidate.equals(ctx) || candidate.startsWith(ctx + "/")) ? candidate : home;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/logout".equals(path)) {
            // 注销仅接受 POST（带 CSRF）；直接访问时回到首页。
            redirect(req, resp, "/home");
            return;
        }
        if (currentUser(req) != null) {
            redirect(req, resp, "/home");
            return;
        }
        if ("/register".equals(path)) {
            view(req, resp, "register");
            return;
        }
        req.setAttribute("next", safeNext(req, req.getParameter("next")));
        req.setAttribute("loginValue", "");
        view(req, resp, "login");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/login".equals(path)) {
            handleLogin(req, resp);
        } else if ("/register".equals(path)) {
            handleRegister(req, resp);
        } else if ("/logout".equals(path)) {
            handleLogout(req, resp);
        } else {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    private void handleLogin(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String login = req.getParameter("login");
        String password = req.getParameter("password");
        String next = safeNext(req, req.getParameter("next"));
        try {
            UserService.LoginOutcome outcome = userService.login(login, password);
            HttpSession old = req.getSession(false);
            if (old != null) {
                old.invalidate();
            }
            HttpSession session = req.getSession(true);
            session.setAttribute("loginUserId", outcome.getUserId());
            session.setAttribute("authVersion", outcome.getTokenVersion());
            session.setMaxInactiveInterval(30 * 60);
            Csrf.ensure(session);
            String msg = "欢迎回来，" + outcome.getNickname() + "！";
            if (outcome.getFirstLoginBonus() > 0) {
                msg += " 首次登录奖励 " + outcome.getFirstLoginBonus() + " 积分已到账。";
            }
            session.setAttribute("flashSuccess", msg);
            redirectUrl(req, resp, next);
        } catch (BizException e) {
            req.setAttribute("loginError", e.getMessage());
            req.setAttribute("loginValue", ValidationUtil.trim(login));
            req.setAttribute("next", next);
            view(req, resp, "login");
        }
    }

    private void handleRegister(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String username = req.getParameter("username");
        String nickname = req.getParameter("nickname");
        String email = req.getParameter("email");
        String password = req.getParameter("password");
        String confirm = req.getParameter("confirmPassword");
        try {
            userService.register(username, nickname, email, password, confirm);
            flashSuccess(req, "注册成功！首次登录还将获得 100 积分新手奖励，快去登录吧。");
            redirect(req, resp, "/login");
        } catch (BizException e) {
            req.setAttribute("registerError", e.getMessage());
            req.setAttribute("registerUsername", username == null ? "" : username);
            req.setAttribute("registerNickname", nickname == null ? "" : nickname);
            req.setAttribute("registerEmail", email == null ? "" : email);
            view(req, resp, "register");
        }
    }

    private void handleLogout(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        HttpSession fresh = req.getSession(true);
        Csrf.ensure(fresh);
        fresh.setAttribute("flashSuccess", "你已安全退出登录，期待下次再见。");
        redirect(req, resp, "/home");
    }
}
