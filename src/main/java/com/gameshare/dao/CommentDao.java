package com.gameshare.dao;

import com.gameshare.entity.Comment;
import com.gameshare.util.Jdbc;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.Collections;
import java.util.List;

public class CommentDao {

    private static final String COMMENT_SELECT =
            "SELECT cm.*, cu.nickname AS cu_nickname, cu.avatar_url AS cu_avatar, cu.role AS cu_role, "
                    + "ru.nickname AS ru_nickname, "
                    + "EXISTS(SELECT 1 FROM comment_likes cl WHERE cl.comment_id = cm.id AND cl.user_id = ?) AS liked_by_me "
                    + "FROM comments cm JOIN users cu ON cu.id = cm.user_id "
                    + "LEFT JOIN users ru ON ru.id = cm.reply_to_user_id ";

    private Comment readComment(ResultSet rs) throws SQLException {
        Comment cm = new Comment();
        cm.setId(rs.getLong("id"));
        cm.setPostId(rs.getLong("post_id"));
        cm.setUserId(rs.getLong("user_id"));
        long root = rs.getLong("root_id");
        cm.setRootId(rs.wasNull() ? null : root);
        long parent = rs.getLong("parent_id");
        cm.setParentId(rs.wasNull() ? null : parent);
        long replyTo = rs.getLong("reply_to_user_id");
        cm.setReplyToUserId(rs.wasNull() ? null : replyTo);
        cm.setContent(rs.getString("content"));
        cm.setLikeCount(rs.getInt("like_count"));
        cm.setStatus(rs.getString("status"));
        cm.setCreatedAt(rs.getObject("created_at", LocalDateTime.class));
        cm.setUpdatedAt(rs.getObject("updated_at", LocalDateTime.class));
        return cm;
    }

    private Comment mapComment(ResultSet rs) throws SQLException {
        Comment cm = readComment(rs);
        cm.setUserNickname(rs.getString("cu_nickname"));
        cm.setUserAvatar(rs.getString("cu_avatar"));
        cm.setUserRole(rs.getString("cu_role"));
        cm.setReplyToNickname(rs.getString("ru_nickname"));
        cm.setLiked(rs.getBoolean("liked_by_me"));
        return cm;
    }

    public Comment findById(Connection c, long commentId, long viewerId) throws SQLException {
        return Jdbc.one(c, COMMENT_SELECT + "WHERE cm.id = ?", this::mapComment, viewerId, commentId);
    }

    public Comment lockById(Connection c, long commentId) throws SQLException {
        return Jdbc.one(c, "SELECT * FROM comments WHERE id = ? FOR UPDATE", this::readComment, commentId);
    }

    public List<Comment> listTopLevel(Connection c, long postId, long viewerId, int limit, int offset)
            throws SQLException {
        String sql = COMMENT_SELECT
                + "WHERE cm.post_id = ? AND cm.root_id IS NULL "
                + "ORDER BY cm.created_at ASC, cm.id ASC LIMIT ? OFFSET ?";
        return Jdbc.list(c, sql, this::mapComment, viewerId, postId, limit, offset);
    }

    public long countTopLevel(Connection c, long postId) throws SQLException {
        Long n = Jdbc.one(c, "SELECT COUNT(*) AS n FROM comments WHERE post_id = ? AND root_id IS NULL",
                rs -> rs.getLong("n"), postId);
        return n == null ? 0 : n;
    }

    public List<Comment> listReplies(Connection c, long postId, List<Long> rootIds, long viewerId)
            throws SQLException {
        if (rootIds == null || rootIds.isEmpty()) {
            return Collections.emptyList();
        }
        String sql = COMMENT_SELECT
                + "WHERE cm.post_id = ? AND cm.root_id IN (" + Jdbc.placeholders(rootIds.size()) + ") "
                + "ORDER BY cm.created_at ASC, cm.id ASC";
        Object[] params = new Object[rootIds.size() + 2];
        params[0] = viewerId;
        params[1] = postId;
        for (int i = 0; i < rootIds.size(); i++) {
            params[i + 2] = rootIds.get(i);
        }
        return Jdbc.list(c, sql, this::mapComment, params);
    }

    public long insert(Connection c, Comment cm) throws SQLException {
        long id = Jdbc.insert(c,
                "INSERT INTO comments (post_id, user_id, root_id, parent_id, reply_to_user_id, content, status) "
                        + "VALUES (?, ?, ?, ?, ?, ?, 'VISIBLE')",
                cm.getPostId(), cm.getUserId(), cm.getRootId(), cm.getParentId(),
                cm.getReplyToUserId(), cm.getContent());
        cm.setId(id);
        return id;
    }

    public int adjustLikeCount(Connection c, long commentId, int delta) throws SQLException {
        return Jdbc.update(c,
                "UPDATE comments SET like_count = GREATEST(like_count + ?, 0) WHERE id = ?", delta, commentId);
    }

    /** 仅当评论当前可见时标记为 REMOVED，返回受影响行数用于同步帖子评论计数。 */
    public int markRemoved(Connection c, long commentId) throws SQLException {
        return Jdbc.update(c,
                "UPDATE comments SET status = 'REMOVED' WHERE id = ? AND status = 'VISIBLE'", commentId);
    }

    public boolean hasLike(Connection c, long commentId, long userId) throws SQLException {
        return Jdbc.one(c, "SELECT 1 FROM comment_likes WHERE comment_id = ? AND user_id = ?",
                rs -> 1, commentId, userId) != null;
    }

    public int insertLike(Connection c, long commentId, long userId) throws SQLException {
        return Jdbc.update(c,
                "INSERT IGNORE INTO comment_likes (comment_id, user_id) VALUES (?, ?)", commentId, userId);
    }

    public int deleteLike(Connection c, long commentId, long userId) throws SQLException {
        return Jdbc.update(c, "DELETE FROM comment_likes WHERE comment_id = ? AND user_id = ?",
                commentId, userId);
    }
}
