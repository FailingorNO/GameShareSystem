package com.gameshare.web;

import com.gameshare.service.StorageService;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.OutputStream;
import java.nio.file.Files;
import java.nio.file.Path;

/** 安全地提供上传目录中的图片：只读取上传根目录内的常规文件，不提供目录列表。 */
@WebServlet(urlPatterns = "/uploads/*")
public class UploadServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        Path file = StorageService.resolveRelative(pathInfo);
        if (file == null || !Files.isRegularFile(file)) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        String name = file.getFileName().toString();
        resp.setContentType(StorageService.contentType(name));
        resp.setHeader("X-Content-Type-Options", "nosniff");
        resp.setHeader("Cache-Control", "public, max-age=86400");
        long length = Files.size(file);
        if (length <= Integer.MAX_VALUE) {
            resp.setContentLengthLong(length);
        }
        try (OutputStream out = resp.getOutputStream()) {
            Files.copy(file, out);
        }
    }
}
