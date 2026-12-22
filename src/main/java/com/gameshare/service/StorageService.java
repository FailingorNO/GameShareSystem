package com.gameshare.service;

import com.gameshare.util.BizException;

import javax.servlet.http.Part;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Locale;
import java.util.UUID;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * 图片上传存储：文件保存在应用外部目录（可用 JVM 参数 gameshare.upload.dir
 * 或环境变量 GAMESHARE_UPLOAD_DIR 配置），数据库只存 /uploads/... 访问路径，
 * 由 UploadServlet 统一读取，避免把用户上传文件直接写入部署目录。
 */
public final class StorageService {
    private static final Logger LOG = Logger.getLogger(StorageService.class.getName());
    public static final long MAX_AVATAR_BYTES = 2L * 1024 * 1024;
    public static final long MAX_POST_IMAGE_BYTES = 5L * 1024 * 1024;
    private static final DateTimeFormatter MONTH_DIR = DateTimeFormatter.ofPattern("yyyyMM");
    private static final Path ROOT = resolveRoot();

    private StorageService() {
    }

    private static Path resolveRoot() {
        String configured = System.getProperty("gameshare.upload.dir");
        if (configured == null || configured.trim().isEmpty()) {
            configured = System.getenv("GAMESHARE_UPLOAD_DIR");
        }
        if (configured != null && !configured.trim().isEmpty()) {
            return Paths.get(configured.trim()).toAbsolutePath().normalize();
        }
        String catalinaBase = System.getProperty("catalina.base");
        if (catalinaBase != null && !catalinaBase.trim().isEmpty()) {
            return Paths.get(catalinaBase, "gameshare-uploads").toAbsolutePath().normalize();
        }
        return Paths.get(System.getProperty("user.home"), ".gameshare", "uploads")
                .toAbsolutePath().normalize();
    }

    public static Path getRoot() {
        return ROOT;
    }

    public static void ensureRoot() {
        try {
            Files.createDirectories(ROOT);
        } catch (IOException e) {
            throw new IllegalStateException("无法创建上传目录：" + ROOT, e);
        }
    }

    private static String detectExtension(byte[] header) {
        if (header == null) {
            return null;
        }
        if (header.length >= 3 && (header[0] & 0xFF) == 0xFF && (header[1] & 0xFF) == 0xD8
                && (header[2] & 0xFF) == 0xFF) {
            return "jpg";
        }
        if (header.length >= 8 && (header[0] & 0xFF) == 0x89 && header[1] == 'P' && header[2] == 'N'
                && header[3] == 'G' && header[4] == 0x0D && header[5] == 0x0A
                && header[6] == 0x1A && header[7] == 0x0A) {
            return "png";
        }
        if (header.length >= 6 && header[0] == 'G' && header[1] == 'I' && header[2] == 'F'
                && header[3] == '8' && (header[4] == '7' || header[4] == '9') && header[5] == 'a') {
            return "gif";
        }
        if (header.length >= 12 && header[0] == 'R' && header[1] == 'I' && header[2] == 'F'
                && header[3] == 'F' && header[8] == 'W' && header[9] == 'E'
                && header[10] == 'B' && header[11] == 'P') {
            return "webp";
        }
        return null;
    }

    /**
     * 校验并保存一张图片。仅接受通过文件头魔数校验的 JPG / PNG / GIF / WEBP，
     * 文件名随机生成，不信任客户端提交的文件名或扩展名。
     */
    public static String saveImage(Part part, String folder, long maxBytes) {
        if (part == null || part.getSize() <= 0) {
            return null;
        }
        if (!"avatars".equals(folder) && !"posts".equals(folder)) {
            throw new IllegalArgumentException("非法的上传目录");
        }
        if (part.getSize() > maxBytes) {
            throw new BizException("图片大小不能超过 " + (maxBytes / (1024 * 1024)) + "MB");
        }
        String extension;
        try (InputStream in = part.getInputStream()) {
            extension = detectExtension(in.readNBytes(16));
        } catch (IOException e) {
            throw new BizException("读取上传图片失败，请重试");
        }
        if (extension == null) {
            throw new BizException("仅支持 JPG、PNG、GIF、WEBP 格式的图片");
        }
        String month = LocalDateTime.now(PointsService.ZONE).format(MONTH_DIR);
        String relativeDir = folder + "/" + month;
        String fileName = UUID.randomUUID().toString().replace("-", "") + "." + extension;
        try {
            ensureRoot();
            Path dir = ROOT.resolve(relativeDir).normalize();
            if (!dir.startsWith(ROOT)) {
                throw new BizException("非法的上传路径");
            }
            Files.createDirectories(dir);
            Path target = dir.resolve(fileName).normalize();
            if (!target.startsWith(ROOT)) {
                throw new BizException("非法的上传路径");
            }
            try (InputStream in = part.getInputStream()) {
                Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
            }
            return "/uploads/" + relativeDir + "/" + fileName;
        } catch (IOException e) {
            LOG.log(Level.WARNING, "保存上传图片失败", e);
            throw new BizException("图片保存失败，请稍后重试");
        }
    }

    /** 清理被替换的旧头像等文件；仅允许删除上传根目录内的文件。 */
    public static void deleteQuietly(String url) {
        if (url == null || !url.startsWith("/uploads/")) {
            return;
        }
        Path path = resolveRelative(url.substring("/uploads/".length()));
        if (path == null) {
            return;
        }
        try {
            Files.deleteIfExists(path);
        } catch (IOException e) {
            LOG.log(Level.FINE, "删除旧上传文件失败：" + path, e);
        }
    }

    /** 将 /uploads/ 后面的相对路径安全解析到上传根目录内，拒绝 ..、绝对路径和反斜杠。 */
    public static Path resolveRelative(String relativePath) {
        if (relativePath == null) {
            return null;
        }
        String rel = relativePath.replace('\\', '/');
        while (rel.startsWith("/")) {
            rel = rel.substring(1);
        }
        if (rel.isEmpty() || rel.contains("..") || rel.contains(":") || rel.contains("\0")) {
            return null;
        }
        try {
            Path candidate = ROOT.resolve(rel).normalize();
            return candidate.startsWith(ROOT) ? candidate : null;
        } catch (RuntimeException e) {
            return null;
        }
    }

    public static String contentType(String fileName) {
        String lower = fileName == null ? "" : fileName.toLowerCase(Locale.ROOT);
        if (lower.endsWith(".png")) {
            return "image/png";
        }
        if (lower.endsWith(".gif")) {
            return "image/gif";
        }
        if (lower.endsWith(".webp")) {
            return "image/webp";
        }
        if (lower.endsWith(".jpg") || lower.endsWith(".jpeg")) {
            return "image/jpeg";
        }
        return "application/octet-stream";
    }
}
