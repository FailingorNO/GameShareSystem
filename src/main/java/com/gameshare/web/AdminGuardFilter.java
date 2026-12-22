package com.gameshare.web;

import com.gameshare.entity.User;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/** 管理后台入口守卫：必须已登录且角色为 ADMIN，否则返回 403。 */
public class AdminGuardFilter implements Filter {
    @Override
    public void init(FilterConfig filterConfig) {
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        Object user = req.getAttribute("loginUser");
        if (!(user instanceof User) || !((User) user).isAdmin()) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "此区域仅管理员可访问，普通用户没有审核与账号管理权限");
            return;
        }
        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
    }
}
