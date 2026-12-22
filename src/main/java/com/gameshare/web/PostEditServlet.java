package com.gameshare.web;

import com.gameshare.entity.Post;
import com.gameshare.entity.PostImage;
import com.gameshare.entity.User;
import com.gameshare.service.CategoryService;
import com.gameshare.service.PostService;
import com.gameshare.service.StorageService;
import com.gameshare.util.BizException;
import com.gameshare.util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

/** 发布/编辑帖子（multipart 表单，支持多图上传；编辑后重新进入待审核）。 */
@WebServlet(urlPatterns = {"/post/new", "/post/edit"})
@MultipartConfig(maxFileSize = 5L * 1024 * 1024, maxRequestSize = 36L * 1024 * 1024,
        fileSizeThreshold = 1024 * 1024)
public class PostEditServlet extends BaseServlet {
    private final PostService postService = new PostService();
    private final CategoryService categoryService = new CategoryService();

    private void showForm(HttpServletRequest req, HttpServletResponse resp, Post form, String tagsText,
                          List<PostImage> existingImages, Set<Long> keptImageIds, boolean isEdit)
            throws ServletException, IOException {
        req.setAttribute("form", form);
        req.setAttribute("tagsText", tagsText);
        req.setAttribute("existingImages", existingImages);
        req.setAttribute("keptImageIds", keptImageIds);
        req.setAttribute("isEdit", isEdit);
        req.setAttribute("categories", categoryService.listAll());
        req.setAttribute("maxImages", PostService.MAX_IMAGES);
        view(req, resp, "post-form");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!requireLogin(req, resp)) {
            return;
        }
        User user = currentUser(req);
        if ("/post/new".equals(req.getServletPath())) {
            Post form = new Post();
            Long categoryId = com.gameshare.util.WebUtils.longParamOrNull(req, "category");
            if (categoryId != null) {
                form.setCategoryId(categoryId);
            }
            showForm(req, resp, form, "", Collections.emptyList(), Collections.emptySet(), false);
            return;
        }
        long postId = ValidationUtil.parseLong(req.getParameter("id"), 0L);
        if (postId <= 0) {
            flashError(req, "帖子不存在或链接有误");
            redirect(req, resp, "/my/posts");
            return;
        }
        try {
            Post post = postService.getOwnedPostForEdit(user.getId(), postId);
            Set<Long> kept = new LinkedHashSet<>();
            for (PostImage img : post.getImages()) {
                kept.add(img.getId());
            }
            showForm(req, resp, post, ValidationUtil.joinTags(post.getTags()), post.getImages(), kept, true);
        } catch (BizException e) {
            flashError(req, e.getMessage());
            redirect(req, resp, "/my/posts");
        }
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
        boolean isEdit = "/post/edit".equals(req.getServletPath());
        long postId = ValidationUtil.parseLong(req.getParameter("id"), 0L);
        if (isEdit && postId <= 0) {
            flashError(req, "帖子不存在或链接有误");
            redirect(req, resp, "/my/posts");
            return;
        }

        String title;
        String content;
        long categoryId;
        String tagsText;
        Set<Long> keptIds = new LinkedHashSet<>();
        List<Part> imageParts = new ArrayList<>();
        try {
            title = req.getParameter("title") == null ? "" : req.getParameter("title").trim();
            content = req.getParameter("content") == null ? "" : req.getParameter("content").trim();
            categoryId = ValidationUtil.parseLong(req.getParameter("categoryId"), 0L);
            tagsText = req.getParameter("tags") == null ? "" : req.getParameter("tags").trim();
            String[] keepValues = req.getParameterValues("keepImage");
            if (keepValues != null) {
                for (String v : keepValues) {
                    long id = ValidationUtil.parseLong(v, 0L);
                    if (id > 0) {
                        keptIds.add(id);
                    }
                }
            }
            Collection<Part> parts = req.getParts();
            for (Part part : parts) {
                if ("newImages".equals(part.getName()) && part.getSize() > 0) {
                    imageParts.add(part);
                }
            }
        } catch (IllegalStateException e) {
            flashError(req, "上传内容超过大小限制：单张图片不能超过 5MB，最多上传 6 张图片。请重新提交。");
            redirect(req, resp, "/my/posts");
            return;
        }

        List<PostImage> existingImages = Collections.emptyList();
        if (isEdit) {
            try {
                existingImages = postService.getOwnedPostForEdit(user.getId(), postId).getImages();
            } catch (BizException e) {
                flashError(req, e.getMessage());
                redirect(req, resp, "/my/posts");
                return;
            }
        }
        Post form = new Post();
        form.setId(postId);
        form.setTitle(title);
        form.setContent(content);
        form.setCategoryId(categoryId);

        if (keptIds.size() + imageParts.size() > PostService.MAX_IMAGES) {
            formError(req, resp, form, tagsText, existingImages, keptIds, isEdit,
                    "帖子最多保留和上传共 " + PostService.MAX_IMAGES + " 张图片");
            return;
        }

        List<String> newUrls = new ArrayList<>();
        try {
            for (Part part : imageParts) {
                String url = StorageService.saveImage(part, "posts", StorageService.MAX_POST_IMAGE_BYTES);
                if (url != null) {
                    newUrls.add(url);
                }
            }
        } catch (BizException e) {
            for (String url : newUrls) {
                StorageService.deleteQuietly(url);
            }
            formError(req, resp, form, tagsText, existingImages, keptIds, isEdit,
                    e.getMessage() + "。请重新选择图片后提交。");
            return;
        }

        try {
            if (isEdit) {
                postService.updatePost(user.getId(), postId, title, content, categoryId, tagsText,
                        new ArrayList<>(keptIds), newUrls);
                for (PostImage old : existingImages) {
                    if (!keptIds.contains(old.getId())) {
                        StorageService.deleteQuietly(old.getImageUrl());
                    }
                }
                flashSuccess(req, "修改已提交审核，审核通过后将重新在社区公开展示。");
                redirect(req, resp, "/post?id=" + postId);
            } else {
                PostService.CreateOutcome outcome = postService.createPost(user.getId(), title, content,
                        categoryId, tagsText, newUrls);
                String msg = "帖子已提交审核，管理员通过后会展示在社区首页。";
                if (outcome.getAwardedPoints() > 0) {
                    msg += " 发帖奖励 +" + outcome.getAwardedPoints() + " 积分已到账。";
                }
                flashSuccess(req, msg);
                redirect(req, resp, "/post?id=" + outcome.getPostId());
            }
        } catch (BizException e) {
            for (String url : newUrls) {
                StorageService.deleteQuietly(url);
            }
            formError(req, resp, form, tagsText, existingImages, keptIds, isEdit, e.getMessage());
        } catch (RuntimeException e) {
            for (String url : newUrls) {
                StorageService.deleteQuietly(url);
            }
            throw e;
        }
    }

    private void formError(HttpServletRequest req, HttpServletResponse resp, Post form, String tagsText,
                           List<PostImage> existingImages, Set<Long> keptImageIds, boolean isEdit, String message)
            throws ServletException, IOException {
        req.setAttribute("formError", message);
        showForm(req, resp, form, tagsText, existingImages, keptImageIds, isEdit);
    }
}
