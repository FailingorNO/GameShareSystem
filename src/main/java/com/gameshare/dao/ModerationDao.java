package com.gameshare.dao;

import com.gameshare.entity.Comment;
import com.gameshare.entity.CommentReport;
import com.gameshare.entity.DashboardStats;
import com.gameshare.entity.ModerationLog;
import com.gameshare.util.Jdbc;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.List;

public class ModerationDao {

    public long countPendingPosts(Connection c) throws SQLException {
        Long n = Jdbc.one(c,
                "SELECT COUNT(*) AS n FROM posts WHERE status = 'PENDING' AND deleted_at IS NULL",
                rs -> rs.getLong("n"));
        return n == null ? 0 : n;
    }

    public long countPendingReportComments(Connection c) throws SQLException {
        Long n = Jdbc.one(c,
                "SELECT COUNT(DISTINCT comment_id) AS n FROM comment_reports WHERE status = 'PENDING'",
                rs -> rs.getLong("n"));
        return n == null ? 0 : n;
    }

    private static final String PENDING_REPORT_SELECT =
            "SELECT r.*, p.title AS post_title, "
                    + "cu.nickname AS cm_user_nickname, cu.avatar_url AS cm_user_avatar, cu.role AS cm_user_role, "
                    + "ru.nickname AS cm_reply_nickname, "
                    + "reporter.nickname AS reporter_nickname, reporter.avatar_url AS reporter_avatar, "
                    + "cm.id AS cm_id, cm.post_id AS cm_post_id, cm.user_id AS cm_user_id, "
                    + "cm.root_id AS cm_root_id, cm.parent_id AS cm_parent_id, "
                    + "cm.reply_to_user_id AS cm_reply_to_user_id, cm.content AS cm_content, "
                    + "cm.like_count AS cm_like_count, cm.status AS cm_status, "
                    + "cm.created_at AS cm_created_at, cm.updated_at AS cm_updated_at "
                    + "FROM comment_reports r "
                    + "JOIN comments cm ON cm.id = r.comment_id "
                    + "JOIN users cu ON cu.id = cm.user_id "
                    + "LEFT JOIN users ru ON ru.id = cm.reply_to_user_id "
                    + "JOIN users reporter ON reporter.id = r.reporter_id "
                    + "JOIN posts p ON p.id = cm.post_id ";

    private CommentReport mapPendingReport(ResultSet rs) throws SQLException {
        CommentReport r = new CommentReport();
        r.setId(rs.getLong("id"));
        r.setCommentId(rs.getLong("comment_id"));
        r.setReporterId(rs.getLong("reporter_id"));
        r.setReasonCode(rs.getString("reason_code"));
        r.setDetail(rs.getString("detail"));
        r.setStatus(rs.getString("status"));
        r.setCreatedAt(rs.getObject("created_at", LocalDateTime.class));
        r.setReporterNickname(rs.getString("reporter_nickname"));
        r.setReporterAvatar(rs.getString("reporter_avatar"));
        Comment cm = new Comment();
        cm.setId(rs.getLong("cm_id"));
        cm.setPostId(rs.getLong("cm_post_id"));
        cm.setUserId(rs.getLong("cm_user_id"));
        long root = rs.getLong("cm_root_id");
        cm.setRootId(rs.wasNull() ? null : root);
        long parent = rs.getLong("cm_parent_id");
        cm.setParentId(rs.wasNull() ? null : parent);
        long replyTo = rs.getLong("cm_reply_to_user_id");
        cm.setReplyToUserId(rs.wasNull() ? null : replyTo);
        cm.setContent(rs.getString("cm_content"));
        cm.setLikeCount(rs.getInt("cm_like_count"));
        cm.setStatus(rs.getString("cm_status"));
        cm.setCreatedAt(rs.getObject("cm_created_at", LocalDateTime.class));
        cm.setUpdatedAt(rs.getObject("cm_updated_at", LocalDateTime.class));
        cm.setUserNickname(rs.getString("cm_user_nickname"));
        cm.setUserAvatar(rs.getString("cm_user_avatar"));
        cm.setUserRole(rs.getString("cm_user_role"));
        cm.setReplyToNickname(rs.getString("cm_reply_nickname"));
        r.setComment(cm);
        r.setPostId(cm.getPostId());
        r.setPostTitle(rs.getString("post_title"));
        return r;
    }

    public List<CommentReport> listPendingReports(Connection c) throws SQLException {
        return Jdbc.list(c,
                PENDING_REPORT_SELECT + "WHERE r.status = 'PENDING' ORDER BY r.created_at ASC, r.id ASC",
                this::mapPendingReport);
    }

    public List<CommentReport> lockPendingReportsByComment(Connection c, long commentId) throws SQLException {
        return Jdbc.list(c,
                "SELECT * FROM comment_reports WHERE comment_id = ? AND status = 'PENDING' "
                        + "ORDER BY id FOR UPDATE",
                rs -> {
                    CommentReport r = new CommentReport();
                    r.setId(rs.getLong("id"));
                    r.setCommentId(rs.getLong("comment_id"));
                    r.setReporterId(rs.getLong("reporter_id"));
                    r.setReasonCode(rs.getString("reason_code"));
                    r.setDetail(rs.getString("detail"));
                    r.setStatus(rs.getString("status"));
                    r.setCreatedAt(rs.getObject("created_at", LocalDateTime.class));
                    return r;
                }, commentId);
    }

    public int resolvePendingReports(Connection c, long commentId, String status, long adminId, String note)
            throws SQLException {
        return Jdbc.update(c,
                "UPDATE comment_reports SET status = ?, handled_by = ?, handled_at = NOW(), resolution_note = ? "
                        + "WHERE comment_id = ? AND status = 'PENDING'",
                status, adminId, note, commentId);
    }

    public boolean hasReported(Connection c, long commentId, long reporterId) throws SQLException {
        return Jdbc.one(c,
                "SELECT 1 FROM comment_reports WHERE comment_id = ? AND reporter_id = ?",
                rs -> 1, commentId, reporterId) != null;
    }

    public long insertReport(Connection c, long commentId, long reporterId, String reasonCode, String detail)
            throws SQLException {
        return Jdbc.insert(c,
                "INSERT INTO comment_reports (comment_id, reporter_id, reason_code, detail) "
                        + "VALUES (?, ?, ?, ?)",
                commentId, reporterId, reasonCode, detail);
    }

    public long insertLog(Connection c, ModerationLog log) throws SQLException {
        long id = Jdbc.insert(c,
                "INSERT INTO moderation_logs (admin_id, target_type, target_id, action, detail) "
                        + "VALUES (?, ?, ?, ?, ?)",
                log.getAdminId(), log.getTargetType(), log.getTargetId(), log.getAction(), log.getDetail());
        log.setId(id);
        return id;
    }

    private ModerationLog mapLog(ResultSet rs) throws SQLException {
        ModerationLog m = new ModerationLog();
        m.setId(rs.getLong("id"));
        m.setAdminId(rs.getLong("admin_id"));
        m.setTargetType(rs.getString("target_type"));
        m.setTargetId(rs.getLong("target_id"));
        m.setAction(rs.getString("action"));
        m.setDetail(rs.getString("detail"));
        m.setCreatedAt(rs.getObject("created_at", LocalDateTime.class));
        m.setAdminNickname(rs.getString("admin_nickname"));
        return m;
    }

    private static final String LOG_SELECT =
            "SELECT m.*, u.nickname AS admin_nickname FROM moderation_logs m "
                    + "JOIN users u ON u.id = m.admin_id ";

    public List<ModerationLog> listRecentLogs(Connection c, int limit) throws SQLException {
        return Jdbc.list(c,
                LOG_SELECT + "ORDER BY m.created_at DESC, m.id DESC LIMIT ?",
                this::mapLog, limit);
    }

    public List<ModerationLog> listRecentLogsByTarget(Connection c, String targetType, int limit)
            throws SQLException {
        return Jdbc.list(c,
                LOG_SELECT + "WHERE m.target_type = ? ORDER BY m.created_at DESC, m.id DESC LIMIT ?",
                this::mapLog, targetType, limit);
    }

    public DashboardStats loadDashboardStats(Connection c) throws SQLException {
        String sql = "SELECT "
                + "(SELECT COUNT(*) FROM users) AS user_count, "
                + "(SELECT COUNT(*) FROM users WHERE role = 'USER') AS normal_user_count, "
                + "(SELECT COUNT(*) FROM users WHERE status = 'ACTIVE') AS active_user_count, "
                + "(SELECT COUNT(*) FROM posts WHERE deleted_at IS NULL) AS post_count, "
                + "(SELECT COUNT(*) FROM posts WHERE status = 'APPROVED' AND deleted_at IS NULL) AS approved_post_count, "
                + "(SELECT COUNT(*) FROM posts WHERE status = 'PENDING' AND deleted_at IS NULL) AS pending_post_count, "
                + "(SELECT COUNT(*) FROM comment_reports WHERE status = 'PENDING') AS pending_report_count, "
                + "(SELECT COUNT(DISTINCT comment_id) FROM comment_reports WHERE status = 'PENDING') AS pending_report_comment_count, "
                + "(SELECT COUNT(*) FROM comments WHERE status = 'VISIBLE') AS comment_count, "
                + "(SELECT COUNT(*) FROM mall_orders) AS order_count, "
                + "(SELECT COUNT(*) FROM posts WHERE deleted_at IS NULL AND created_at >= CURDATE() "
                + "AND created_at < DATE_ADD(CURDATE(), INTERVAL 1 DAY)) AS today_posts, "
                + "(SELECT COUNT(*) FROM comments WHERE created_at >= CURDATE() "
                + "AND created_at < DATE_ADD(CURDATE(), INTERVAL 1 DAY)) AS today_comments, "
                + "(SELECT COUNT(*) FROM users WHERE created_at >= CURDATE() "
                + "AND created_at < DATE_ADD(CURDATE(), INTERVAL 1 DAY)) AS today_new_users";
        return Jdbc.one(c, sql, rs -> {
            DashboardStats s = new DashboardStats();
            s.setUserCount(rs.getLong("user_count"));
            s.setNormalUserCount(rs.getLong("normal_user_count"));
            s.setActiveUserCount(rs.getLong("active_user_count"));
            s.setPostCount(rs.getLong("post_count"));
            s.setApprovedPostCount(rs.getLong("approved_post_count"));
            s.setPendingPostCount(rs.getLong("pending_post_count"));
            s.setPendingReportCount(rs.getLong("pending_report_count"));
            s.setPendingReportCommentCount(rs.getLong("pending_report_comment_count"));
            s.setCommentCount(rs.getLong("comment_count"));
            s.setOrderCount(rs.getLong("order_count"));
            s.setTodayPosts(rs.getLong("today_posts"));
            s.setTodayComments(rs.getLong("today_comments"));
            s.setTodayNewUsers(rs.getLong("today_new_users"));
            return s;
        });
    }
}
