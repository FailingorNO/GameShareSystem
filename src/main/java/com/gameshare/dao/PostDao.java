package com.gameshare.dao;

import com.gameshare.entity.Category;
import com.gameshare.entity.Post;
import com.gameshare.entity.PostImage;
import com.gameshare.entity.User;
import com.gameshare.util.Jdbc;
import com.gameshare.util.ValidationUtil;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class PostDao {

    private static final String POST_SELECT =
            "SELECT p.*, "
                    + "c.name AS c_name, c.slug AS c_slug, c.icon AS c_icon, c.description AS c_desc, "
                    + "c.color AS c_color, c.sort_order AS c_sort_order, c.created_at AS c_created_at, "
                    + "u.nickname AS u_nickname, u.avatar_url AS u_avatar, u.role AS u_role, "
                    + "u.points AS u_points, u.status AS u_status, u.created_at AS u_created_at, "
                    + "u.comment_banned_until AS u_banned, "
                    + "(SELECT pi.image_url FROM post_images pi WHERE pi.post_id = p.id "
                    + "ORDER BY pi.sort_order, pi.id LIMIT 1) AS cover_url "
                    + "FROM posts p "
                    + "JOIN post_categories c ON c.id = p.category_id "
                    + "JOIN users u ON u.id = p.user_id ";

    private Post readPost(ResultSet rs) throws SQLException {
        Post p = new Post();
        p.setId(rs.getLong("id"));
        p.setUserId(rs.getLong("user_id"));
        p.setCategoryId(rs.getLong("category_id"));
        p.setTitle(rs.getString("title"));
        p.setContent(rs.getString("content"));
        p.setStatus(rs.getString("status"));
        p.setRejectReason(rs.getString("reject_reason"));
        p.setLikeCount(rs.getInt("like_count"));
        p.setFavoriteCount(rs.getInt("favorite_count"));
        p.setCommentCount(rs.getInt("comment_count"));
        p.setViewCount(rs.getInt("view_count"));
        long reviewer = rs.getLong("reviewed_by");
        p.setReviewedBy(rs.wasNull() ? null : reviewer);
        p.setReviewedAt(rs.getObject("reviewed_at", LocalDateTime.class));
        p.setDeletedAt(rs.getObject("deleted_at", LocalDateTime.class));
        p.setCreatedAt(rs.getObject("created_at", LocalDateTime.class));
        p.setUpdatedAt(rs.getObject("updated_at", LocalDateTime.class));
        return p;
    }

    private Post mapPost(ResultSet rs) throws SQLException {
        Post p = readPost(rs);

        Category c = new Category();
        c.setId(p.getCategoryId());
        c.setName(rs.getString("c_name"));
        c.setSlug(rs.getString("c_slug"));
        c.setIcon(rs.getString("c_icon"));
        c.setDescription(rs.getString("c_desc"));
        c.setColor(rs.getString("c_color"));
        c.setSortOrder(rs.getInt("c_sort_order"));
        c.setCreatedAt(rs.getObject("c_created_at", LocalDateTime.class));
        p.setCategory(c);

        User author = new User();
        author.setId(p.getUserId());
        author.setNickname(rs.getString("u_nickname"));
        author.setAvatarUrl(rs.getString("u_avatar"));
        author.setRole(rs.getString("u_role"));
        author.setPoints(rs.getInt("u_points"));
        author.setStatus(rs.getString("u_status"));
        author.setCreatedAt(rs.getObject("u_created_at", LocalDateTime.class));
        author.setCommentBannedUntil(rs.getObject("u_banned", LocalDateTime.class));
        p.setAuthor(author);

        p.setCoverUrl(rs.getString("cover_url"));
        return p;
    }

    public Post findById(Connection c, long id) throws SQLException {
        return Jdbc.one(c, POST_SELECT + "WHERE p.id = ?", this::mapPost, id);
    }

    public Post lockById(Connection c, long id) throws SQLException {
        return Jdbc.one(c, "SELECT * FROM posts WHERE id = ? FOR UPDATE", this::readPost, id);
    }

    private String publicWhere(String keyword, Long categoryId, List<Object> params) {
        StringBuilder where = new StringBuilder(" WHERE p.status = 'APPROVED' AND p.deleted_at IS NULL ");
        if (categoryId != null) {
            where.append(" AND p.category_id = ? ");
            params.add(categoryId);
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            String like = "%" + ValidationUtil.escapeLike(keyword.trim()) + "%";
            where.append(" AND (p.title LIKE ? OR p.content LIKE ? OR EXISTS ("
                    + "SELECT 1 FROM post_tags pt JOIN tags t ON t.id = pt.tag_id "
                    + "WHERE pt.post_id = p.id AND t.name LIKE ?)) ");
            params.add(like);
            params.add(like);
            params.add(like);
        }
        return where.toString();
    }

    public long countPublic(Connection c, String keyword, Long categoryId) throws SQLException {
        List<Object> params = new ArrayList<>();
        String where = publicWhere(keyword, categoryId, params);
        Long n = Jdbc.one(c, "SELECT COUNT(*) AS n FROM posts p " + where,
                rs -> rs.getLong("n"), params.toArray());
        return n == null ? 0 : n;
    }

    public List<Post> listPublic(Connection c, String keyword, Long categoryId, String sort, int limit, int offset)
            throws SQLException {
        List<Object> params = new ArrayList<>();
        String where = publicWhere(keyword, categoryId, params);
        String order = "hot".equals(sort)
                ? " ORDER BY (p.like_count * 3 + p.favorite_count * 2 + p.comment_count * 4) DESC, p.created_at DESC, p.id DESC "
                : " ORDER BY p.created_at DESC, p.id DESC ";
        String sql = POST_SELECT + where + order + "LIMIT ? OFFSET ?";
        params.add(limit);
        params.add(offset);
        return Jdbc.list(c, sql, this::mapPost, params.toArray());
    }

    public List<Post> listFeatured(Connection c, int limit) throws SQLException {
        String sql = POST_SELECT
                + "WHERE p.status = 'APPROVED' AND p.deleted_at IS NULL "
                + "ORDER BY (p.like_count * 3 + p.favorite_count * 2 + p.comment_count * 4) DESC, "
                + "p.created_at DESC, p.id DESC LIMIT ?";
        return Jdbc.list(c, sql, this::mapPost, limit);
    }

    private String userWhere(long userId, String status, List<Object> params) {
        StringBuilder where = new StringBuilder(" WHERE p.user_id = ? AND p.deleted_at IS NULL ");
        params.add(userId);
        if (status != null && !status.isEmpty() && !"ALL".equals(status)) {
            where.append(" AND p.status = ? ");
            params.add(status);
        }
        return where.toString();
    }

    public long countByUser(Connection c, long userId, String status) throws SQLException {
        List<Object> params = new ArrayList<>();
        String where = userWhere(userId, status, params);
        Long n = Jdbc.one(c, "SELECT COUNT(*) AS n FROM posts p " + where,
                rs -> rs.getLong("n"), params.toArray());
        return n == null ? 0 : n;
    }

    public List<Post> listByUser(Connection c, long userId, String status, int limit, int offset)
            throws SQLException {
        List<Object> params = new ArrayList<>();
        String where = userWhere(userId, status, params);
        String sql = POST_SELECT + where + " ORDER BY p.created_at DESC, p.id DESC LIMIT ? OFFSET ?";
        params.add(limit);
        params.add(offset);
        return Jdbc.list(c, sql, this::mapPost, params.toArray());
    }

    private String adminWhere(String status, String keyword, List<Object> params) {
        StringBuilder where = new StringBuilder(" WHERE p.deleted_at IS NULL ");
        if (status != null && !status.isEmpty() && !"ALL".equals(status)) {
            where.append(" AND p.status = ? ");
            params.add(status);
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            String like = "%" + ValidationUtil.escapeLike(keyword.trim()) + "%";
            where.append(" AND (p.title LIKE ? OR p.content LIKE ? OR u.nickname LIKE ? OR u.username LIKE ?) ");
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
        }
        return where.toString();
    }

    public long countForAdmin(Connection c, String status, String keyword) throws SQLException {
        List<Object> params = new ArrayList<>();
        String where = adminWhere(status, keyword, params);
        Long n = Jdbc.one(c, "SELECT COUNT(*) AS n FROM posts p JOIN users u ON u.id = p.user_id " + where,
                rs -> rs.getLong("n"), params.toArray());
        return n == null ? 0 : n;
    }

    public List<Post> listForAdmin(Connection c, String status, String keyword, int limit, int offset)
            throws SQLException {
        List<Object> params = new ArrayList<>();
        String where = adminWhere(status, keyword, params);
        String sql = POST_SELECT + where
                + " ORDER BY CASE p.status WHEN 'PENDING' THEN 0 WHEN 'APPROVED' THEN 1 ELSE 2 END, "
                + "p.created_at DESC, p.id DESC LIMIT ? OFFSET ?";
        params.add(limit);
        params.add(offset);
        return Jdbc.list(c, sql, this::mapPost, params.toArray());
    }

    public long countFavorites(Connection c, long userId) throws SQLException {
        Long n = Jdbc.one(c,
                "SELECT COUNT(*) AS n FROM post_favorites pf JOIN posts p ON p.id = pf.post_id "
                        + "WHERE pf.user_id = ? AND p.status = 'APPROVED' AND p.deleted_at IS NULL",
                rs -> rs.getLong("n"), userId);
        return n == null ? 0 : n;
    }

    public List<Post> listFavorites(Connection c, long userId, int limit, int offset) throws SQLException {
        String sql = POST_SELECT
                + "JOIN post_favorites pf ON pf.post_id = p.id "
                + "WHERE pf.user_id = ? AND p.status = 'APPROVED' AND p.deleted_at IS NULL "
                + "ORDER BY pf.created_at DESC, p.id DESC LIMIT ? OFFSET ?";
        return Jdbc.list(c, sql, this::mapPost, userId, limit, offset);
    }

    public long insertPost(Connection c, Post p) throws SQLException {
        long id = Jdbc.insert(c,
                "INSERT INTO posts (user_id, category_id, title, content, status) VALUES (?, ?, ?, ?, 'PENDING')",
                p.getUserId(), p.getCategoryId(), p.getTitle(), p.getContent());
        p.setId(id);
        return id;
    }

    public int updatePostContent(Connection c, long id, long categoryId, String title, String content)
            throws SQLException {
        return Jdbc.update(c,
                "UPDATE posts SET category_id = ?, title = ?, content = ?, status = 'PENDING', "
                        + "reject_reason = NULL, reviewed_by = NULL, reviewed_at = NULL "
                        + "WHERE id = ? AND deleted_at IS NULL",
                categoryId, title, content, id);
    }

    public int softDelete(Connection c, long id, long userId) throws SQLException {
        return Jdbc.update(c,
                "UPDATE posts SET deleted_at = NOW() WHERE id = ? AND user_id = ? AND deleted_at IS NULL",
                id, userId);
    }

    public int reviewPost(Connection c, long id, String status, String rejectReason, long adminId)
            throws SQLException {
        return Jdbc.update(c,
                "UPDATE posts SET status = ?, reject_reason = ?, reviewed_by = ?, reviewed_at = NOW() "
                        + "WHERE id = ? AND status = 'PENDING' AND deleted_at IS NULL",
                status, rejectReason, adminId, id);
    }

    public int incrementView(Connection c, long id) throws SQLException {
        return Jdbc.update(c, "UPDATE posts SET view_count = view_count + 1 WHERE id = ?", id);
    }

    public int adjustLikeCount(Connection c, long postId, int delta) throws SQLException {
        return Jdbc.update(c,
                "UPDATE posts SET like_count = GREATEST(like_count + ?, 0) WHERE id = ?", delta, postId);
    }

    public int adjustFavoriteCount(Connection c, long postId, int delta) throws SQLException {
        return Jdbc.update(c,
                "UPDATE posts SET favorite_count = GREATEST(favorite_count + ?, 0) WHERE id = ?", delta, postId);
    }

    public int adjustCommentCount(Connection c, long postId, int delta) throws SQLException {
        return Jdbc.update(c,
                "UPDATE posts SET comment_count = GREATEST(comment_count + ?, 0) WHERE id = ?", delta, postId);
    }

    /** 返回 null（从未点赞）、1（当前已赞）或 0（已取消过赞）。 */
    public Integer findLikeState(Connection c, long postId, long userId) throws SQLException {
        return Jdbc.one(c, "SELECT active FROM post_likes WHERE post_id = ? AND user_id = ?",
                rs -> rs.getInt("active"), postId, userId);
    }

    public int insertLike(Connection c, long postId, long userId) throws SQLException {
        return Jdbc.update(c,
                "INSERT INTO post_likes (post_id, user_id, active) VALUES (?, ?, 1)", postId, userId);
    }

    public int updateLikeState(Connection c, long postId, long userId, boolean active) throws SQLException {
        return Jdbc.update(c,
                "UPDATE post_likes SET active = ? WHERE post_id = ? AND user_id = ?",
                active ? 1 : 0, postId, userId);
    }

    public boolean isFavorited(Connection c, long userId, long postId) throws SQLException {
        return Jdbc.one(c, "SELECT 1 FROM post_favorites WHERE user_id = ? AND post_id = ?",
                rs -> 1, userId, postId) != null;
    }

    public int insertFavorite(Connection c, long userId, long postId) throws SQLException {
        return Jdbc.update(c,
                "INSERT IGNORE INTO post_favorites (user_id, post_id) VALUES (?, ?)", userId, postId);
    }

    public void deleteFavorite(Connection c, long userId, long postId) throws SQLException {
        Jdbc.update(c, "DELETE FROM post_favorites WHERE user_id = ? AND post_id = ?", userId, postId);
    }

    // ---------------- 图片 ----------------

    private PostImage mapImage(ResultSet rs) throws SQLException {
        PostImage i = new PostImage();
        i.setId(rs.getLong("id"));
        i.setPostId(rs.getLong("post_id"));
        i.setImageUrl(rs.getString("image_url"));
        i.setSortOrder(rs.getInt("sort_order"));
        i.setCreatedAt(rs.getObject("created_at", LocalDateTime.class));
        return i;
    }

    public List<PostImage> findImages(Connection c, long postId) throws SQLException {
        return Jdbc.list(c,
                "SELECT * FROM post_images WHERE post_id = ? ORDER BY sort_order, id", this::mapImage, postId);
    }

    public void deleteImages(Connection c, long postId) throws SQLException {
        Jdbc.update(c, "DELETE FROM post_images WHERE post_id = ?", postId);
    }

    public long insertImage(Connection c, long postId, String imageUrl, int sortOrder) throws SQLException {
        return Jdbc.insert(c,
                "INSERT INTO post_images (post_id, image_url, sort_order) VALUES (?, ?, ?)",
                postId, imageUrl, sortOrder);
    }

    // ---------------- 标签 ----------------

    public List<String> findTags(Connection c, long postId) throws SQLException {
        return Jdbc.list(c,
                "SELECT t.name FROM post_tags pt JOIN tags t ON t.id = pt.tag_id "
                        + "WHERE pt.post_id = ? ORDER BY t.id",
                rs -> rs.getString("name"), postId);
    }

    public Map<Long, List<String>> findTagsForPosts(Connection c, List<Long> postIds) throws SQLException {
        Map<Long, List<String>> result = new LinkedHashMap<>();
        if (postIds == null || postIds.isEmpty()) {
            return result;
        }
        String sql = "SELECT pt.post_id, t.name FROM post_tags pt JOIN tags t ON t.id = pt.tag_id "
                + "WHERE pt.post_id IN (" + Jdbc.placeholders(postIds.size()) + ") ORDER BY pt.post_id, t.id";
        List<Object[]> rows = Jdbc.list(c, sql, rs -> new Object[]{rs.getLong("post_id"), rs.getString("name")},
                postIds.toArray());
        for (Object[] row : rows) {
            result.computeIfAbsent((Long) row[0], k -> new ArrayList<>()).add((String) row[1]);
        }
        return result;
    }

    public void replaceTags(Connection c, long postId, List<String> tagNames) throws SQLException {
        Jdbc.update(c, "DELETE FROM post_tags WHERE post_id = ?", postId);
        if (tagNames == null) {
            return;
        }
        for (String name : tagNames) {
            Jdbc.update(c, "INSERT IGNORE INTO tags (name) VALUES (?)", name);
            Long tagId = Jdbc.one(c, "SELECT id FROM tags WHERE name = ?", rs -> rs.getLong("id"), name);
            if (tagId != null) {
                Jdbc.update(c, "INSERT IGNORE INTO post_tags (post_id, tag_id) VALUES (?, ?)", postId, tagId);
            }
        }
    }

    public void attachTags(Connection c, List<Post> posts) throws SQLException {
        if (posts == null || posts.isEmpty()) {
            return;
        }
        List<Long> ids = new ArrayList<>();
        for (Post p : posts) {
            ids.add(p.getId());
        }
        Map<Long, List<String>> tags = findTagsForPosts(c, ids);
        for (Post p : posts) {
            p.setTags(tags.getOrDefault(p.getId(), Collections.emptyList()));
        }
    }
}
