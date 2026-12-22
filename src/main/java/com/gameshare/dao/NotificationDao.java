package com.gameshare.dao;

import com.gameshare.entity.Notification;
import com.gameshare.util.Jdbc;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class NotificationDao {

    private static final String SELECT =
            "SELECT n.*, u.nickname AS actor_nickname, u.avatar_url AS actor_avatar, u.role AS actor_role "
                    + "FROM notifications n LEFT JOIN users u ON u.id = n.actor_id ";

    private Notification map(ResultSet rs) throws SQLException {
        Notification n = new Notification();
        n.setId(rs.getLong("id"));
        n.setUserId(rs.getLong("user_id"));
        long actor = rs.getLong("actor_id");
        n.setActorId(rs.wasNull() ? null : actor);
        n.setCategory(rs.getString("category"));
        n.setType(rs.getString("type"));
        n.setTitle(rs.getString("title"));
        n.setContent(rs.getString("content"));
        n.setLinkUrl(rs.getString("link_url"));
        n.setBizType(rs.getString("biz_type"));
        n.setBizId(rs.getString("biz_id"));
        n.setRead(rs.getBoolean("is_read"));
        n.setReadAt(rs.getObject("read_at", LocalDateTime.class));
        n.setCreatedAt(rs.getObject("created_at", LocalDateTime.class));
        n.setActorNickname(rs.getString("actor_nickname"));
        n.setActorAvatar(rs.getString("actor_avatar"));
        n.setActorRole(rs.getString("actor_role"));
        return n;
    }

    public long insert(Connection c, Notification n) throws SQLException {
        long id = Jdbc.insert(c,
                "INSERT INTO notifications (user_id, actor_id, category, type, title, content, link_url, "
                        + "biz_type, biz_id) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
                n.getUserId(), n.getActorId(), n.getCategory(), n.getType(), n.getTitle(),
                n.getContent(), n.getLinkUrl(), n.getBizType(), n.getBizId());
        n.setId(id);
        return id;
    }

    public int countUnread(Connection c, long userId) throws SQLException {
        Integer n = Jdbc.one(c,
                "SELECT COUNT(*) AS n FROM notifications WHERE user_id = ? AND is_read = 0",
                rs -> rs.getInt("n"), userId);
        return n == null ? 0 : n;
    }

    private String listWhere(long userId, String category, boolean unreadOnly, List<Object> params) {
        StringBuilder where = new StringBuilder(" WHERE n.user_id = ? ");
        params.add(userId);
        if ("SYSTEM".equals(category) || "INTERACTION".equals(category)) {
            where.append(" AND n.category = ? ");
            params.add(category);
        }
        if (unreadOnly) {
            where.append(" AND n.is_read = 0 ");
        }
        return where.toString();
    }

    public long countForUser(Connection c, long userId, String category, boolean unreadOnly) throws SQLException {
        List<Object> params = new ArrayList<>();
        String where = listWhere(userId, category, unreadOnly, params);
        Long n = Jdbc.one(c, "SELECT COUNT(*) AS n FROM notifications n " + where,
                rs -> rs.getLong("n"), params.toArray());
        return n == null ? 0 : n;
    }

    public List<Notification> listForUser(Connection c, long userId, String category, boolean unreadOnly,
                                         int limit, int offset) throws SQLException {
        List<Object> params = new ArrayList<>();
        String where = listWhere(userId, category, unreadOnly, params);
        String sql = SELECT + where + " ORDER BY n.created_at DESC, n.id DESC LIMIT ? OFFSET ?";
        params.add(limit);
        params.add(offset);
        return Jdbc.list(c, sql, this::map, params.toArray());
    }

    public Notification findByIdForUser(Connection c, long id, long userId) throws SQLException {
        return Jdbc.one(c, SELECT + "WHERE n.id = ? AND n.user_id = ?", this::map, id, userId);
    }

    public int markRead(Connection c, long id, long userId) throws SQLException {
        return Jdbc.update(c,
                "UPDATE notifications SET is_read = 1, read_at = COALESCE(read_at, NOW()) "
                        + "WHERE id = ? AND user_id = ?",
                id, userId);
    }

    public int markAllRead(Connection c, long userId) throws SQLException {
        return Jdbc.update(c,
                "UPDATE notifications SET is_read = 1, read_at = COALESCE(read_at, NOW()) "
                        + "WHERE user_id = ? AND is_read = 0",
                userId);
    }
}
