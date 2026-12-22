package com.gameshare.dao;

import com.gameshare.entity.User;
import com.gameshare.util.Jdbc;
import com.gameshare.util.ValidationUtil;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class UserDao {

    public User map(ResultSet rs) throws SQLException {
        User u = new User();
        u.setId(rs.getLong("id"));
        u.setUsername(rs.getString("username"));
        u.setNickname(rs.getString("nickname"));
        u.setEmail(rs.getString("email"));
        u.setPasswordHash(rs.getString("password_hash"));
        u.setRole(rs.getString("role"));
        u.setAvatarUrl(rs.getString("avatar_url"));
        u.setBio(rs.getString("bio"));
        u.setPoints(rs.getInt("points"));
        u.setStatus(rs.getString("status"));
        u.setCommentBannedUntil(rs.getObject("comment_banned_until", LocalDateTime.class));
        u.setFirstLoginRewarded(rs.getBoolean("first_login_rewarded"));
        u.setTokenVersion(rs.getInt("token_version"));
        u.setLoginCount(rs.getInt("login_count"));
        u.setLastLoginAt(rs.getObject("last_login_at", LocalDateTime.class));
        u.setCreatedAt(rs.getObject("created_at", LocalDateTime.class));
        u.setUpdatedAt(rs.getObject("updated_at", LocalDateTime.class));
        return u;
    }

    private User mapWithCounts(ResultSet rs) throws SQLException {
        User u = map(rs);
        u.setPostCount(rs.getInt("post_count"));
        u.setCommentCount(rs.getInt("comment_count"));
        return u;
    }

    public User findById(Connection c, long id) throws SQLException {
        return Jdbc.one(c, "SELECT * FROM users WHERE id = ?", this::map, id);
    }

    public User lockById(Connection c, long id) throws SQLException {
        return Jdbc.one(c, "SELECT * FROM users WHERE id = ? FOR UPDATE", this::map, id);
    }

    public User findByUsername(Connection c, String username) throws SQLException {
        return Jdbc.one(c, "SELECT * FROM users WHERE username = ?", this::map, username);
    }

    public User findByUsernameForUpdate(Connection c, String username) throws SQLException {
        return Jdbc.one(c, "SELECT * FROM users WHERE username = ? FOR UPDATE", this::map, username);
    }

    public User findByEmail(Connection c, String email) throws SQLException {
        return Jdbc.one(c, "SELECT * FROM users WHERE email = ?", this::map, email);
    }

    /** 支持用户名或邮箱登录。 */
    public User findByLogin(Connection c, String login) throws SQLException {
        return Jdbc.one(c, "SELECT * FROM users WHERE username = ? OR email = ? LIMIT 1",
                this::map, login, login);
    }

    public User findByLoginForUpdate(Connection c, String login) throws SQLException {
        return Jdbc.one(c, "SELECT * FROM users WHERE username = ? OR email = ? LIMIT 1 FOR UPDATE",
                this::map, login, login);
    }

    public boolean existsUsername(Connection c, String username) throws SQLException {
        return Jdbc.one(c, "SELECT 1 FROM users WHERE username = ?", rs -> 1, username) != null;
    }

    public boolean existsEmail(Connection c, String email) throws SQLException {
        return Jdbc.one(c, "SELECT 1 FROM users WHERE email = ?", rs -> 1, email) != null;
    }

    public long insert(Connection c, User u) throws SQLException {
        return Jdbc.insert(c,
                "INSERT INTO users (username, nickname, email, password_hash, role, avatar_url, bio, "
                        + "points, status, first_login_rewarded) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
                u.getUsername(), u.getNickname(), u.getEmail(), u.getPasswordHash(),
                u.getRole(), u.getAvatarUrl(), u.getBio(), u.getPoints(), u.getStatus(),
                u.isFirstLoginRewarded() ? 1 : 0);
    }

    public int updateProfile(Connection c, long id, String nickname, String email, String bio, String avatarUrl)
            throws SQLException {
        return Jdbc.update(c,
                "UPDATE users SET nickname = ?, email = ?, bio = ?, avatar_url = ? WHERE id = ?",
                nickname, email, bio, avatarUrl, id);
    }

    public int updatePassword(Connection c, long id, String passwordHash) throws SQLException {
        return Jdbc.update(c,
                "UPDATE users SET password_hash = ?, token_version = token_version + 1 WHERE id = ?",
                passwordHash, id);
    }

    public int touchLogin(Connection c, long id) throws SQLException {
        return Jdbc.update(c,
                "UPDATE users SET last_login_at = NOW(), login_count = login_count + 1 WHERE id = ?", id);
    }

    public int markFirstLoginRewarded(Connection c, long id) throws SQLException {
        return Jdbc.update(c, "UPDATE users SET first_login_rewarded = 1 WHERE id = ?", id);
    }

    public int updatePoints(Connection c, long id, int points) throws SQLException {
        return Jdbc.update(c, "UPDATE users SET points = ? WHERE id = ?", points, id);
    }

    public int incrementTokenVersion(Connection c, long id) throws SQLException {
        return Jdbc.update(c, "UPDATE users SET token_version = token_version + 1 WHERE id = ?", id);
    }

    public int updateStatusForNormalUser(Connection c, long id, String status) throws SQLException {
        return Jdbc.update(c,
                "UPDATE users SET status = ?, token_version = token_version + 1 "
                        + "WHERE id = ? AND role = 'USER'", status, id);
    }

    public int updateStatusForNormalUserWithoutTokenBump(Connection c, long id, String status) throws SQLException {
        return Jdbc.update(c,
                "UPDATE users SET status = ? WHERE id = ? AND role = 'USER'", status, id);
    }

    /** days 为 null 表示解除评论封禁；否则从“当前时间/原截止时间较晚者”起顺延。 */
    public int updateCommentBan(Connection c, long id, Integer days) throws SQLException {
        if (days == null) {
            return Jdbc.update(c,
                    "UPDATE users SET comment_banned_until = NULL WHERE id = ?", id);
        }
        return Jdbc.update(c,
                "UPDATE users SET comment_banned_until = "
                        + "DATE_ADD(GREATEST(COALESCE(comment_banned_until, NOW()), NOW()), INTERVAL ? DAY) "
                        + "WHERE id = ?", days, id);
    }

    // ---------------- 关注关系 ----------------

    public boolean isFollowing(Connection c, long followerId, long followeeId) throws SQLException {
        return Jdbc.one(c,
                "SELECT 1 FROM user_follows WHERE follower_id = ? AND followee_id = ?",
                rs -> 1, followerId, followeeId) != null;
    }

    public int follow(Connection c, long followerId, long followeeId) throws SQLException {
        return Jdbc.update(c,
                "INSERT IGNORE INTO user_follows (follower_id, followee_id) VALUES (?, ?)",
                followerId, followeeId);
    }

    public int unfollow(Connection c, long followerId, long followeeId) throws SQLException {
        return Jdbc.update(c,
                "DELETE FROM user_follows WHERE follower_id = ? AND followee_id = ?",
                followerId, followeeId);
    }

    public int countFollowers(Connection c, long userId) throws SQLException {
        Integer n = Jdbc.one(c,
                "SELECT COUNT(*) AS n FROM user_follows WHERE followee_id = ?", rs -> rs.getInt("n"), userId);
        return n == null ? 0 : n;
    }

    public int countFollowing(Connection c, long userId) throws SQLException {
        Integer n = Jdbc.one(c,
                "SELECT COUNT(*) AS n FROM user_follows WHERE follower_id = ?", rs -> rs.getInt("n"), userId);
        return n == null ? 0 : n;
    }

    // ---------------- 管理后台：普通用户管理 ----------------

    private String adminWhere(String keyword, String status, List<Object> params) {
        StringBuilder where = new StringBuilder(" WHERE u.role = 'USER' ");
        if (keyword != null && !keyword.trim().isEmpty()) {
            String like = "%" + ValidationUtil.escapeLike(keyword.trim()) + "%";
            where.append(" AND (u.username LIKE ? OR u.nickname LIKE ? OR u.email LIKE ?) ");
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if ("ACTIVE".equals(status) || "DISABLED".equals(status)) {
            where.append(" AND u.status = ? ");
            params.add(status);
        }
        return where.toString();
    }

    public long countNormalUsers(Connection c, String keyword, String status) throws SQLException {
        List<Object> params = new ArrayList<>();
        String where = adminWhere(keyword, status, params);
        Long n = Jdbc.one(c, "SELECT COUNT(*) AS n FROM users u " + where,
                rs -> rs.getLong("n"), params.toArray());
        return n == null ? 0 : n;
    }

    public List<User> listNormalUsers(Connection c, String keyword, String status, int limit, int offset)
            throws SQLException {
        List<Object> params = new ArrayList<>();
        String where = adminWhere(keyword, status, params);
        String sql = "SELECT u.*, "
                + "(SELECT COUNT(*) FROM posts p WHERE p.user_id = u.id AND p.deleted_at IS NULL) AS post_count, "
                + "(SELECT COUNT(*) FROM comments cm WHERE cm.user_id = u.id AND cm.status = 'VISIBLE') AS comment_count "
                + "FROM users u " + where + " ORDER BY u.created_at DESC, u.id DESC LIMIT ? OFFSET ?";
        params.add(limit);
        params.add(offset);
        return Jdbc.list(c, sql, this::mapWithCounts, params.toArray());
    }

    public List<User> listActiveNormalUsers(Connection c) throws SQLException {
        return Jdbc.list(c,
                "SELECT * FROM users WHERE role = 'USER' AND status = 'ACTIVE' ORDER BY id",
                this::map);
    }

    public List<Long> listActiveNormalUserIds(Connection c) throws SQLException {
        return Jdbc.list(c,
                "SELECT id FROM users WHERE role = 'USER' AND status = 'ACTIVE' ORDER BY id",
                rs -> rs.getLong("id"));
    }

    public List<User> listTopUsers(Connection c, int limit) throws SQLException {
        return Jdbc.list(c,
                "SELECT * FROM users WHERE status = 'ACTIVE' AND role = 'USER' "
                        + "ORDER BY points DESC, id ASC LIMIT ?",
                this::map, limit);
    }
}
