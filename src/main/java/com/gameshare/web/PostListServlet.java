package com.gameshare.web;

import com.gameshare.entity.Page;
import com.gameshare.entity.Post;
import com.gameshare.service.CategoryService;
import com.gameshare.service.PostService;
import com.gameshare.util.WebUtils;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(urlPatterns = "/posts")
public class PostListServlet extends BaseServlet {
    private static final int PAGE_SIZE = 9;
    private final PostService postService = new PostService();
    private final CategoryService categoryService = new CategoryService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String keyword = req.getParameter("q") == null ? "" : req.getParameter("q").trim();
        Long categoryId = WebUtils.longParamOrNull(req, "category");
        String sort = "hot".equals(req.getParameter("sort")) ? "hot" : "latest";
        int page = WebUtils.pageParam(req);
        Page<Post> pageResult = postService.listPublic(keyword, categoryId, sort, page, PAGE_SIZE);

        req.setAttribute("searchKeyword", keyword);
        req.setAttribute("selectedCategory", categoryId);
        req.setAttribute("sort", sort);
        req.setAttribute("categories", categoryService.listWithPublicPostCounts());
        String prefix = req.getContextPath() + "/posts?q=" + WebUtils.encode(keyword)
                + "&sort=" + sort + (categoryId == null ? "" : "&category=" + categoryId) + "&page=";
        setPagination(req, pageResult, prefix);
        view(req, resp, "posts");
    }
}
