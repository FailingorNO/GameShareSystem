package com.gameshare.web;

import com.gameshare.entity.User;
import com.gameshare.service.UserService;
import com.gameshare.util.BizException;
import com.gameshare.util.WebUtils;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(urlPatterns = "/user/follow")
public class FollowServlet extends BaseServlet {
    private final UserService userService = new UserService();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        User viewer = currentUser(req);
        Long targetId = WebUtils.longParamOrNull(req, "userId");
        if (targetId == null) {
            flashError(req, "用户不存在或链接有误");
            redirect(req, resp, "/posts");
            return;
        }
        try {
            UserService.FollowOutcome outcome = userService.toggleFollow(viewer.getId(), targetId);
            flashSuccess(req, outcome.isFollowing() ? "关注成功，TA 会收到你的关注通知" : "已取消关注");
        } catch (BizException e) {
            flashError(req, e.getMessage());
        }
        redirect(req, resp, "/user?id=" + targetId);
    }
}
