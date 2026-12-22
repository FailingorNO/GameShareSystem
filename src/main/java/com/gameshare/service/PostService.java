package com.gameshare.service;

import com.gameshare.dao.CategoryDao;
import com.gameshare.dao.PostDao;
import com.gameshare.dao.UserDao;
import com.gameshare.entity.Category;
import com.gameshare.entity.Page;
import com.gameshare.entity.Post;
import com.gameshare.entity.PostImage;
import com.gameshare.entity.User;
import com.gameshare.util.BizException;
import com.gameshare.util.Database;
import com.gameshare.util.ValidationUtil;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/** 社区帖子：发布、编辑、删除、列表/详情、点赞、收藏。 */
public class PostService {
    public static final int MAX_IMAGES = 6;

    private final PostDao postDao = new PostDao();
    private final CategoryDao categoryDao = new CategoryDao();
    private final UserDao userDao = new UserDao();
    private final UserService userService = new UserService();
    private final PointsService pointsService = new PointsService();
    private final NotificationService notificationService = new NotificationService();

    public static class CreateOutcome {
        private final long postId;
        private final int awardedPoints;

        public CreateOutcome(long postId, int awardedPoints) {
            this.postId = postId;
            this.awardedPoints = awardedPoints;
        }

        public long getPostId() {
            return postId;
        }

        public int getAwardedPoints() {
            return awardedPoints;
        }
    }

    public static class LikeOutcome {
        private final boolean liked;
        private final int likeCount;
        private final String message;

        public LikeOutcome(boolean liked, int likeCount, String message) {
            this.liked = liked;
            this.likeCount = likeCount;
            this.message = message;
        }

        public boolean isLiked() {
            return liked;
        }

        public int getLikeCount() {
            return likeCount;
        }

        public String getMessage() {
            return message;
        }
    }

    public static class FavoriteOutcome {
        private final boolean favorited;
        private final int favoriteCount;
        private final String message;

        public FavoriteOutcome(boolean favorited, int favoriteCount, String message) {
            this.favorited = favorited;
            this.favoriteCount = favoriteCount;
            this.message = message;
        }

        public boolean isFavorited() {
            return favorited;
        }

        public int getFavoriteCount() {
            return favoriteCount;
        }

        public String getMessage() {
            return message;
        }
    }

    private static int safePage(long total, int pageSize, int requested) {
        int totalPages = (int) Math.ceil((double) total / pageSize);
        return Math.max(1, Math.min(requested, Math.max(1, totalPages)));
    }

    private static String normalizePublicSort(String sort) {
        return "hot".equals(sort) ? "hot" : "latest";
    }

    private static String normalizeStatus(String status, String defaultStatus) {
        if (status == null || status.trim().isEmpty()) {
            return defaultStatus;
        }
        String s = status.trim().toUpperCase();
        if ("ALL".equals(s) || "PENDING".equals(s) || "APPROVED".equals(s) || "REJECTED".equals(s)) {
            return s;
        }
        return defaultStatus;
    }

    public Page<Post> listPublic(String keyword, Long categoryId, String sort, int page, int pageSize) {
        String kw = ValidationUtil.trim(keyword);
        if (kw.length() > 60) {
            kw = kw.substring(0, 60);
        }
        final String finalKw = kw;
        final String finalSort = normalizePublicSort(sort);
        return Database.read(c -> {
            long total = postDao.countPublic(c, finalKw, categoryId);
            int safePage = safePage(total, pageSize, page);
            List<Post> list = postDao.listPublic(c, finalKw, categoryId, finalSort, pageSize,
                    (safePage - 1) * pageSize);
            postDao.attachTags(c, list);
            return new Page<>(list, safePage, pageSize, total);
        });
    }

    public List<Post> listFeatured(int limit) {
        return Database.read(c -> {
            List<Post> list = postDao.listFeatured(c, limit);
            postDao.attachTags(c, list);
            return list;
        });
    }

    public Page<Post> listByUser(long userId, String status, int page, int pageSize) {
        final String finalStatus = normalizeStatus(status, "ALL");
        return Database.read(c -> {
            long total = postDao.countByUser(c, userId, finalStatus);
            int safePage = safePage(total, pageSize, page);
            List<Post> list = postDao.listByUser(c, userId, finalStatus, pageSize, (safePage - 1) * pageSize);
            postDao.attachTags(c, list);
            return new Page<>(list, safePage, pageSize, total);
        });
    }

    public Page<Post> listForAdmin(String status, String keyword, int page, int pageSize) {
        final String finalStatus = normalizeStatus(status, "PENDING");
        String kw = ValidationUtil.trim(keyword);
        if (kw.length() > 60) {
            kw = kw.substring(0, 60);
        }
        final String finalKw = kw;
        return Database.read(c -> {
            long total = postDao.countForAdmin(c, finalStatus, finalKw);
            int safePage = safePage(total, pageSize, page);
            List<Post> list = postDao.listForAdmin(c, finalStatus, finalKw, pageSize, (safePage - 1) * pageSize);
            postDao.attachTags(c, list);
            return new Page<>(list, safePage, pageSize, total);
        });
    }

    public Page<Post> listFavorites(long userId, int page, int pageSize) {
        return Database.read(c -> {
            long total = postDao.countFavorites(c, userId);
            int safePage = safePage(total, pageSize, page);
            List<Post> list = postDao.listFavorites(c, userId, pageSize, (safePage - 1) * pageSize);
            postDao.attachTags(c, list);
            return new Page<>(list, safePage, pageSize, total);
        });
    }

    public long countUserPosts(long userId, String status) {
        final String finalStatus = normalizeStatus(status, "ALL");
        return Database.read(c -> postDao.countByUser(c, userId, finalStatus));
    }

    /**
     * 获取详情并校验可见性：已通过审核的帖子对所有人可见；待审核/被驳回的帖子仅作者和管理员可见；
     * 已软删除的帖子对所有人不可见。
     */
    public Post getVisiblePost(long postId, long viewerId, boolean viewerIsAdmin) {
        return Database.read(c -> {
            Post post = postDao.findById(c, postId);
            if (post == null || post.getDeletedAt() != null) {
                throw new BizException("帖子不存在或已被删除");
            }
            boolean owner = post.getUserId() == viewerId;
            if (!post.isApproved() && !owner && !viewerIsAdmin) {
                throw new BizException("帖子不存在或暂未公开展示");
            }
            post.setImages(postDao.findImages(c, postId));
            post.setTags(postDao.findTags(c, postId));
            User author = userDao.findById(c, post.getUserId());
            if (author != null) {
                userService.applyDecorations(c, author);
                post.setAuthor(author);
            }
            if (viewerId > 0) {
                post.setLiked(Integer.valueOf(1).equals(postDao.findLikeState(c, postId, viewerId)));
                post.setFavorited(postDao.isFavorited(c, viewerId, postId));
            }
            return post;
        });
    }

    public void recordView(long postId) {
        Database.read(c -> postDao.incrementView(c, postId));
    }

    public Post getOwnedPostForEdit(long userId, long postId) {
        return Database.read(c -> {
            Post post = postDao.findById(c, postId);
            if (post == null || post.getDeletedAt() != null) {
                throw new BizException("帖子不存在或已被删除");
            }
            if (post.getUserId() != userId) {
                throw new BizException("你只能编辑自己发布的帖子");
            }
            post.setImages(postDao.findImages(c, postId));
            post.setTags(postDao.findTags(c, postId));
            return post;
        });
    }

    private String validateTitle(String title) {
        return ValidationUtil.requireText(title, "标题", 2, 80);
    }

    private String validateContent(String content) {
        String body = ValidationUtil.trim(content);
        if (body.length() < 10 || body.length() > 10000) {
            throw new BizException("正文长度需在 10 - 10000 个字符之间");
        }
        return body;
    }

    public CreateOutcome createPost(long userId, String title, String content, long categoryId,
                                    String tagsRaw, List<String> imageUrls) {
        String safeTitle = validateTitle(title);
        String safeContent = validateContent(content);
        List<String> tags = ValidationUtil.parseTags(tagsRaw, 5, 20);
        List<String> images = imageUrls == null ? Collections.emptyList() : imageUrls;
        if (images.size() > MAX_IMAGES) {
            throw new BizException("最多上传 " + MAX_IMAGES + " 张图片");
        }
        return Database.tx(c -> {
            Category category = categoryDao.findById(c, categoryId);
            if (category == null) {
                throw new BizException("请选择有效的帖子分类");
            }
            Post post = new Post();
            post.setUserId(userId);
            post.setCategoryId(categoryId);
            post.setTitle(safeTitle);
            post.setContent(safeContent);
            post.setStatus("PENDING");
            long postId = postDao.insertPost(c, post);
            for (int i = 0; i < images.size(); i++) {
                postDao.insertImage(c, postId, images.get(i), i);
            }
            postDao.replaceTags(c, postId, tags);
            int awarded = pointsService.grant(c, userId, PointsService.SOURCE_POST,
                    "PUBLISH_POST:" + postId, "POST", String.valueOf(postId),
                    "发布帖子《" + safeTitle + "》奖励。");
            return new CreateOutcome(postId, awarded);
        });
    }

    /**
     * 编辑自己的帖子。内容变更后必须重新进入待审核状态；已保留图片按原 URL 重新落库，
     * 新上传图片追加在后，最多 6 张；编辑不重复发放发帖积分。
     */
    public void updatePost(long userId, long postId, String title, String content, long categoryId,
                           String tagsRaw, List<Long> keptImageIds, List<String> newImageUrls) {
        String safeTitle = validateTitle(title);
        String safeContent = validateContent(content);
        List<String> tags = ValidationUtil.parseTags(tagsRaw, 5, 20);
        Set<Long> keepIds = keptImageIds == null ? Collections.emptySet() : new HashSet<>(keptImageIds);
        List<String> newImages = newImageUrls == null ? Collections.emptyList() : newImageUrls;
        Database.tx(c -> {
            Post post = postDao.lockById(c, postId);
            if (post == null || post.getDeletedAt() != null) {
                throw new BizException("帖子不存在或已被删除");
            }
            if (post.getUserId() != userId) {
                throw new BizException("你只能编辑自己发布的帖子");
            }
            if (categoryDao.findById(c, categoryId) == null) {
                throw new BizException("请选择有效的帖子分类");
            }
            List<PostImage> existing = postDao.findImages(c, postId);
            List<String> finalUrls = new ArrayList<>();
            for (PostImage img : existing) {
                if (keepIds.contains(img.getId())) {
                    finalUrls.add(img.getImageUrl());
                }
            }
            finalUrls.addAll(newImages);
            if (finalUrls.size() > MAX_IMAGES) {
                throw new BizException("帖子最多保留和上传共 " + MAX_IMAGES + " 张图片");
            }
            postDao.updatePostContent(c, postId, categoryId, safeTitle, safeContent);
            postDao.deleteImages(c, postId);
            for (int i = 0; i < finalUrls.size(); i++) {
                postDao.insertImage(c, postId, finalUrls.get(i), i);
            }
            postDao.replaceTags(c, postId, tags);
            return null;
        });
    }

    public void deletePost(long userId, long postId) {
        Database.tx(c -> {
            Post post = postDao.lockById(c, postId);
            if (post == null || post.getDeletedAt() != null) {
                throw new BizException("帖子不存在或已被删除");
            }
            if (post.getUserId() != userId) {
                throw new BizException("你只能删除自己发布的帖子");
            }
            postDao.softDelete(c, postId, userId);
            return null;
        });
    }

    public LikeOutcome toggleLike(long userId, long postId) {
        return Database.tx(c -> {
            Post post = postDao.lockById(c, postId);
            if (post == null || post.getDeletedAt() != null || !post.isApproved()) {
                throw new BizException("帖子不存在或暂未公开展示");
            }
            if (post.getUserId() == userId) {
                throw new BizException("不能给自己的帖子点赞哦");
            }
            Integer state = postDao.findLikeState(c, postId, userId);
            if (state != null && state == 1) {
                postDao.updateLikeState(c, postId, userId, false);
                postDao.adjustLikeCount(c, postId, -1);
                return new LikeOutcome(false, Math.max(0, post.getLikeCount() - 1), "已取消点赞");
            }
            if (state == null) {
                postDao.insertLike(c, postId, userId);
                postDao.adjustLikeCount(c, postId, 1);
                int ownAward = pointsService.grant(c, userId, PointsService.SOURCE_LIKE,
                        "LIKE_POST:" + userId + ":" + postId, "POST", String.valueOf(postId),
                        "点赞帖子《" + post.getTitle() + "》。");
                pointsService.grant(c, post.getUserId(), PointsService.SOURCE_POST_LIKED,
                        "POST_LIKED:" + post.getUserId() + ":" + postId + ":" + userId,
                        "POST", String.valueOf(postId), "帖子《" + post.getTitle() + "》被点赞。");
                notificationService.postLiked(c, post.getUserId(), userId, postId, post.getTitle());
                String msg = ownAward > 0 ? "点赞成功，获得 " + ownAward + " 积分" : "点赞成功";
                return new LikeOutcome(true, post.getLikeCount() + 1, msg);
            }
            postDao.updateLikeState(c, postId, userId, true);
            postDao.adjustLikeCount(c, postId, 1);
            return new LikeOutcome(true, post.getLikeCount() + 1, "已重新点赞（积分奖励不重复发放）");
        });
    }

    public FavoriteOutcome toggleFavorite(long userId, long postId) {
        return Database.tx(c -> {
            Post post = postDao.lockById(c, postId);
            if (post == null || post.getDeletedAt() != null || !post.isApproved()) {
                throw new BizException("帖子不存在或暂未公开展示");
            }
            if (postDao.isFavorited(c, userId, postId)) {
                postDao.deleteFavorite(c, userId, postId);
                postDao.adjustFavoriteCount(c, postId, -1);
                return new FavoriteOutcome(false, Math.max(0, post.getFavoriteCount() - 1), "已取消收藏");
            }
            int inserted = postDao.insertFavorite(c, userId, postId);
            if (inserted > 0) {
                postDao.adjustFavoriteCount(c, postId, 1);
            }
            return new FavoriteOutcome(true, post.getFavoriteCount() + (inserted > 0 ? 1 : 0), "收藏成功，可在“我的收藏”中查看");
        });
    }
}
