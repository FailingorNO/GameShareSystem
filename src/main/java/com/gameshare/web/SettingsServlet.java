package com.gameshare.web;

import com.gameshare.entity.User;
import com.gameshare.service.StorageService;
import com.gameshare.service.UserService;
import com.gameshare.util.BizException;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import java.io.IOException;
import java.util.Locale;

/** 个人资料与头像设置（multipart 表单）。 */
@WebServlet(urlPatterns = "/user/settings")
@MultipartConfig(maxFileSize = 2L * 1024 * 1024, maxRequestSize = 6L * 1024 * 1024,
        fileSizeThreshold = 512 * 1024)
public class SettingsServlet extends BaseServlet {
    private final UserService userService = new UserService();

    private void show(HttpServletRequest req, HttpServletResponse resp, String nickname, String email, String bio)
            throws ServletException, IOException {
        req.setAttribute("formNickname", nickname);
        req.setAttribute("formEmail", email);
        req.setAttribute("formBio", bio);
        view(req, resp, "settings");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        User user = currentUser(req);
        show(req, resp, user.getNickname(), user.getEmail(), user.getBio());
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        if (!ensureCsrf(req, resp)) {
            return;
        }
        User user = currentUser(req);
        String oldAvatar = user.getAvatarUrl();
        String nickname;
        String email;
        String bio;
        String newAvatarUrl = null;
        try {
            nickname = req.getParameter("nickname") == null ? "" : req.getParameter("nickname").trim();
            email = req.getParameter("email") == null ? "" : req.getParameter("email").trim();
            bio = req.getParameter("bio") == null ? "" : req.getParameter("bio").trim();
            String contentType = req.getContentType();
            if (contentType != null && contentType.toLowerCase(Locale.ROOT).startsWith("multipart/")) {
                Part avatarPart = req.getPart("avatar");
                if (avatarPart != null && avatarPart.getSize() > 0) {
                    newAvatarUrl = StorageService.saveImage(avatarPart, "avatars",
                            StorageService.MAX_AVATAR_BYTES);
                }
            }
        } catch (IllegalStateException e) {
            flashError(req, "头像文件不能超过 2MB，请选择更小的图片");
            redirect(req, resp, "/user/settings");
            return;
        } catch (BizException e) {
            flashError(req, e.getMessage());
            redirect(req, resp, "/user/settings");
            return;
        }
        try {
            userService.updateProfile(user.getId(), nickname, email, bio, newAvatarUrl);
            if (newAvatarUrl != null && oldAvatar != null && !oldAvatar.equals(newAvatarUrl)) {
                StorageService.deleteQuietly(oldAvatar);
            }
            flashSuccess(req, newAvatarUrl != null ? "个人资料与头像已更新" : "个人资料已更新");
            redirect(req, resp, "/user?id=" + user.getId());
        } catch (BizException e) {
            if (newAvatarUrl != null) {
                StorageService.deleteQuietly(newAvatarUrl);
            }
            req.setAttribute("formError", e.getMessage());
            show(req, resp, nickname, email, bio);
        }
    }
}
