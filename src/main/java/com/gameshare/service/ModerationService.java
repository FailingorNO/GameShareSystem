package com.gameshare.service;

import com.gameshare.dao.CommentDao;
import com.gameshare.dao.ModerationDao;
import com.gameshare.dao.PostDao;
import com.gameshare.dao.UserDao;
import com.gameshare.entity.Comment;
import com.gameshare.entity.CommentReport;
import com.gameshare.entity.DashboardStats;
import com.gameshare.entity.ModerationLog;
import com.gameshare.entity.Post;
import com.gameshare.entity.ReportedCommentView;
import com.gameshare.entity.User;
import com.gameshare.util.BizException;
import com.gameshare.util.Database;
import com.gameshare.util.ValidationUtil;

import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** 审核与账号管理：帖子审核、评论举报复核、扣积分/禁评/驳回举报、普通用户账号管理、系统通知。 */
public class ModerationService {
    private static final DateTimeFormatter BAN_TIME_FORMAT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    private final PostDao postDao = new PostDao();
    private final CommentDao commentDao = new CommentDao();
    private final UserDao userDao = new UserDao();
    private final ModerationDao moderationDao = new ModerationDao();
    private final PointsService pointsService = new PointsService();
    private final NotificationService notificationService = new NotificationService();

    private User requireAdmin(Connection c, long adminId) throws SQLException {
        User admin = userDao.findById(c, adminId);
        if (admin == null || !"ADMIN".equals(admin.getRole()) || !"ACTIVE".equals(admin.getStatus())) {
            throw new BizException("需要管理员权限");
        }
        return admin;
    }

    public DashboardStats stats() {
        DashboardStats stats = Database.read(moderationDao::loadDashboardStats);
        return stats == null ? new DashboardStats() : stats;
    }

    public long pendingModerationCount() {
        return Database.read(c -> moderationDao.countPendingPosts(c)
                + moderationDao.countPendingReportComments(c));
    }

    public List<ModerationLog> listRecentLogs(int limit) {
        return Database.read(c -> moderationDao.listRecentLogs(c, limit));
    }

    public List<ModerationLog> listRecentLogsByTarget(String targetType, int limit) {
        return Database.read(c -> moderationDao.listRecentLogsByTarget(c, targetType, limit));
    }

    /** 审核帖子：通过后公开展示；驳回必须填写原因；两者都会写入审核日志并通知作者。 */
    public void reviewPost(long adminId, long postId, String decision, String rawReason) {
        String act = ValidationUtil.trim(decision).toUpperCase();
        if (!"APPROVE".equals(act) && !"REJECT".equals(act)) {
            throw new BizException("无效的审核操作");
        }
        String reason = ValidationUtil.trim(rawReason);
        if ("REJECT".equals(act)) {
            if (reason.length() < 2 || reason.length() > 300) {
                throw new BizException("驳回原因需在 2 - 300 个字符之间");
            }
        } else {
            reason = null;
        }
        final String finalReason = reason;
        Database.tx(c -> {
            requireAdmin(c, adminId);
            Post post = postDao.lockById(c, postId);
            if (post == null || post.getDeletedAt() != null) {
                throw new BizException("帖子不存在或已被删除");
            }
            if (!post.isPending()) {
                throw new BizException("该帖子已被处理，请刷新列表");
            }
            ModerationLog log = new ModerationLog();
            log.setAdminId(adminId);
            log.setTargetType("POST");
            log.setTargetId(postId);
            if ("APPROVE".equals(act)) {
                int rows = postDao.reviewPost(c, postId, "APPROVED", null, adminId);
                if (rows == 0) {
                    throw new BizException("审核失败，帖子状态已发生变化，请刷新重试");
                }
                notificationService.postApproved(c, post.getUserId(), postId, post.getTitle());
                log.setAction("APPROVE_POST");
                log.setDetail("审核通过，公开展示。");
            } else {
                int rows = postDao.reviewPost(c, postId, "REJECTED", finalReason, adminId);
                if (rows == 0) {
                    throw new BizException("审核失败，帖子状态已发生变化，请刷新重试");
                }
                notificationService.postRejected(c, post.getUserId(), postId, post.getTitle(), finalReason);
                log.setAction("REJECT_POST");
                log.setDetail("审核驳回：" + finalReason);
            }
            moderationDao.insertLog(c, log);
            return null;
        });
    }

    /** 待处理举报按评论聚合；同一条评论可被多位用户举报。 */
    public List<ReportedCommentView> listPendingReportedComments() {
        List<CommentReport> reports = Database.read(moderationDao::listPendingReports);
        Map<Long, ReportedCommentView> grouped = new LinkedHashMap<>();
        for (CommentReport report : reports) {
            ReportedCommentView view = grouped.get(report.getCommentId());
            if (view == null) {
                view = new ReportedCommentView();
                view.setComment(report.getComment());
                view.setPostId(report.getPostId());
                view.setPostTitle(report.getPostTitle());
                grouped.put(report.getCommentId(), view);
            }
            view.getReports().add(report);
        }
        return new ArrayList<>(grouped.values());
    }

    /**
     * 处理一条被举报评论的全部待处理举报。action：
     * DEDUCT=扣积分并移除评论；BAN=封禁评论权限并移除评论；DISMISS=未发现不良言行。
     */
    public void resolveReport(long adminId, long commentId, String rawAction,
                              int penaltyPoints, int banDays, String rawNote) {
        String action = ValidationUtil.trim(rawAction).toUpperCase();
        if (!"DEDUCT".equals(action) && !"BAN".equals(action) && !"DISMISS".equals(action)) {
            throw new BizException("请选择有效的处理方式");
        }
        if ("DEDUCT".equals(action) && (penaltyPoints < 1 || penaltyPoints > 100)) {
            throw new BizException("扣积分分值需在 1 - 100 之间");
        }
        if ("BAN".equals(action) && (banDays < 1 || banDays > 365)) {
            throw new BizException("封禁评论权限天数需在 1 - 365 天之间");
        }
        String note = ValidationUtil.trim(rawNote);
        if (note.length() > 300) {
            throw new BizException("处理意见最多 300 个字符");
        }
        final String finalAction = action;
        Database.tx(c -> {
            requireAdmin(c, adminId);
            Comment cm = commentDao.lockById(c, commentId);
            if (cm == null) {
                throw new BizException("评论不存在");
            }
            List<CommentReport> pending = moderationDao.lockPendingReportsByComment(c, commentId);
            if (pending.isEmpty()) {
                throw new BizException("该评论的举报已处理，请刷新页面");
            }
            Post post = postDao.findById(c, cm.getPostId());
            long postId = cm.getPostId();
            String postTitle = post == null ? "原帖子" : post.getTitle();
            long authorId = cm.getUserId();
            String effectiveNote = note;
            if (effectiveNote.isEmpty()) {
                effectiveNote = "DISMISS".equals(finalAction)
                        ? "经复核未发现不良言行。" : "评论内容违反社区友善交流规范。";
            }

            if ("DISMISS".equals(finalAction)) {
                moderationDao.resolvePendingReports(c, commentId, "DISMISSED", adminId, effectiveNote);
                for (CommentReport report : pending) {
                    notificationService.reportResultForPost(c, report.getReporterId(),
                            "举报处理结果：未发现不良言行",
                            "你举报的评论经管理员复核，未发现不良言行。感谢你为维护社区氛围做出的贡献。",
                            postId, commentId);
                }
                notificationService.reportResultForPost(c, authorId, "你的评论举报已结案",
                        "关于你的评论的举报经管理员复核，未发现不良言行，评论保持正常展示。",
                        postId, commentId);
                ModerationLog log = new ModerationLog();
                log.setAdminId(adminId);
                log.setTargetType("COMMENT");
                log.setTargetId(commentId);
                log.setAction("REPORT_DISMISS");
                log.setDetail("举报不成立（未发现不良言行）：" + effectiveNote);
                moderationDao.insertLog(c, log);
                return null;
            }

            if ("DEDUCT".equals(finalAction)) {
                int actual = pointsService.penalizeForReport(c, authorId, penaltyPoints, commentId, effectiveNote);
                int removed = commentDao.markRemoved(c, commentId);
                if (removed > 0) {
                    postDao.adjustCommentCount(c, postId, -1);
                }
                moderationDao.resolvePendingReports(c, commentId, "UPHELD", adminId, effectiveNote);
                String authorContent = "你发布的评论经管理员复核被认定违反社区规范，评论已被移除，并扣除 "
                        + actual + " 积分。"
                        + (actual == 0 ? "（当前积分余额为 0，未实际扣分）" : "")
                        + "处理意见：" + effectiveNote;
                notificationService.reportResultForPost(c, authorId, "评论违规处理通知",
                        authorContent, postId, commentId);
                for (CommentReport report : pending) {
                    notificationService.reportResultForPost(c, report.getReporterId(),
                            "举报处理结果：举报成立",
                            "你举报的评论经复核存在违规，评论已被移除，违规用户已被扣除 " + actual
                                    + " 积分。感谢你为社区环境做出的贡献。",
                            postId, commentId);
                }
                ModerationLog log = new ModerationLog();
                log.setAdminId(adminId);
                log.setTargetType("COMMENT");
                log.setTargetId(commentId);
                log.setAction("REPORT_DEDUCT");
                log.setDetail("举报成立，移除评论并扣除 " + actual + " 积分（申请扣分 " + penaltyPoints
                        + "）。处理意见：" + effectiveNote + "；涉及帖子《" + postTitle + "》。");
                moderationDao.insertLog(c, log);
                return null;
            }

            // BAN
            User author = userDao.lockById(c, authorId);
            if (author == null) {
                throw new BizException("评论作者不存在，无法封禁评论权限");
            }
            userDao.updateCommentBan(c, authorId, banDays);
            User updated = userDao.findById(c, authorId);
            LocalDateTime until = updated == null ? null : updated.getCommentBannedUntil();
            int removed = commentDao.markRemoved(c, commentId);
            if (removed > 0) {
                postDao.adjustCommentCount(c, postId, -1);
            }
            moderationDao.resolvePendingReports(c, commentId, "UPHELD", adminId, effectiveNote);
            String untilText = until == null ? "" : "（至 " + until.format(BAN_TIME_FORMAT) + "）";
            notificationService.reportResultForPost(c, authorId, "评论违规处理通知",
                    "你发布的评论经管理员复核被认定违反社区规范，评论已被移除，评论权限已被暂停 "
                            + banDays + " 天" + untilText + "。处理意见：" + effectiveNote,
                    postId, commentId);
            for (CommentReport report : pending) {
                notificationService.reportResultForPost(c, report.getReporterId(),
                        "举报处理结果：举报成立",
                        "你举报的评论经复核存在违规，评论已被移除，违规用户的评论权限已被暂停 "
                                + banDays + " 天。感谢你为社区环境做出的贡献。",
                        postId, commentId);
            }
            ModerationLog log = new ModerationLog();
            log.setAdminId(adminId);
            log.setTargetType("COMMENT");
            log.setTargetId(commentId);
            log.setAction("REPORT_BAN");
            log.setDetail("举报成立，移除评论并封禁评论权限 " + banDays + " 天" + untilText
                    + "。处理意见：" + effectiveNote + "；涉及帖子《" + postTitle + "》。");
            moderationDao.insertLog(c, log);
            return null;
        });
    }

    /** 管理员启用/停用普通用户账号。 */
    public void setUserStatus(long adminId, long targetUserId, String rawAction) {
        String action = ValidationUtil.trim(rawAction).toUpperCase();
        if (!"DISABLE".equals(action) && !"ENABLE".equals(action)) {
            throw new BizException("无效的账号操作");
        }
        Database.tx(c -> {
            requireAdmin(c, adminId);
            User target = userDao.lockById(c, targetUserId);
            if (target == null || !"USER".equals(target.getRole())) {
                throw new BizException("只能管理普通用户账号");
            }
            boolean disable = "DISABLE".equals(action);
            if (disable && "DISABLED".equals(target.getStatus())) {
                throw new BizException("该账号已经处于停用状态");
            }
            if (!disable && "ACTIVE".equals(target.getStatus())) {
                throw new BizException("该账号已经处于正常状态");
            }
            userDao.updateStatusForNormalUser(c, targetUserId, disable ? "DISABLED" : "ACTIVE");
            ModerationLog log = new ModerationLog();
            log.setAdminId(adminId);
            log.setTargetType("USER");
            log.setTargetId(targetUserId);
            log.setAction(disable ? "DISABLE_USER" : "ENABLE_USER");
            log.setDetail(disable ? "停用普通用户账号 @" + target.getUsername() + "，并使其所有登录会话失效。"
                    : "恢复普通用户账号 @" + target.getUsername() + " 的正常使用。");
            moderationDao.insertLog(c, log);
            if (!disable) {
                notificationService.accountNotice(c, targetUserId, "账号已恢复使用",
                        "你的账号已由管理员恢复为正常状态，现在可以重新登录星游社，继续分享与交流。");
            }
            return null;
        });
    }

    /** 管理员设置/解除普通用户的评论权限封禁；days=0 表示解除。 */
    public void updateCommentBanByAdmin(long adminId, long targetUserId, int days) {
        if (days < 0 || days > 365) {
            throw new BizException("封禁天数需在 0 - 365 之间（0 表示解除）");
        }
        Database.tx(c -> {
            requireAdmin(c, adminId);
            User target = userDao.lockById(c, targetUserId);
            if (target == null || !"USER".equals(target.getRole())) {
                throw new BizException("只能管理普通用户账号");
            }
            ModerationLog log = new ModerationLog();
            log.setAdminId(adminId);
            log.setTargetType("USER");
            log.setTargetId(targetUserId);
            if (days == 0) {
                userDao.updateCommentBan(c, targetUserId, null);
                log.setAction("UNBAN_COMMENT");
                log.setDetail("解除普通用户 @" + target.getUsername() + " 的评论权限封禁。");
                moderationDao.insertLog(c, log);
                notificationService.accountNotice(c, targetUserId, "评论权限已恢复",
                        "你的评论权限已由管理员恢复，现在可以正常发表评论和回复了。请继续友善交流。");
            } else {
                userDao.updateCommentBan(c, targetUserId, days);
                User updated = userDao.findById(c, targetUserId);
                LocalDateTime until = updated == null ? null : updated.getCommentBannedUntil();
                String untilText = until == null ? "" : "（至 " + until.format(BAN_TIME_FORMAT) + "）";
                log.setAction("BAN_COMMENT");
                log.setDetail("封禁普通用户 @" + target.getUsername() + " 的评论权限 " + days + " 天"
                        + untilText + "。");
                moderationDao.insertLog(c, log);
                notificationService.accountNotice(c, targetUserId, "评论权限调整通知",
                        "管理员根据社区规范暂停了你的评论权限 " + days + " 天" + untilText
                                + "。在此期间你仍可浏览、发帖和签到，但暂时不能发表评论或回复。");
            }
            return null;
        });
    }

    /** 平台下发系统通知：可发送给全体活跃普通用户，或指定的一位活跃普通用户。 */
    public int sendPlatformNotice(long adminId, String recipientMode, Long targetUserId,
                                  String title, String content) {
        String mode = ValidationUtil.trim(recipientMode).toUpperCase();
        String safeTitle = ValidationUtil.requireText(title, "通知标题", 2, 80);
        String safeContent = ValidationUtil.requireText(content, "通知内容", 4, 500);
        return Database.tx(c -> {
            requireAdmin(c, adminId);
            List<Long> recipients = new ArrayList<>();
            String scope;
            long logTargetId;
            if ("ALL".equals(mode)) {
                recipients.addAll(userDao.listActiveNormalUserIds(c));
                if (recipients.isEmpty()) {
                    throw new BizException("当前没有可接收通知的活跃普通用户");
                }
                scope = "全体活跃普通用户（" + recipients.size() + " 人）";
                logTargetId = 0L;
            } else if ("USER".equals(mode)) {
                if (targetUserId == null || targetUserId <= 0) {
                    throw new BizException("请选择要接收通知的普通用户");
                }
                User target = userDao.findById(c, targetUserId);
                if (target == null || !"USER".equals(target.getRole()) || !"ACTIVE".equals(target.getStatus())) {
                    throw new BizException("只能向状态正常的普通用户发送通知");
                }
                recipients.add(targetUserId);
                scope = "@" + target.getUsername() + "（" + target.getNickname() + "）";
                logTargetId = targetUserId;
            } else {
                throw new BizException("请选择通知发送范围");
            }
            for (Long uid : recipients) {
                notificationService.create(c, uid, null, "SYSTEM", "PLATFORM_NOTICE",
                        safeTitle, safeContent, "/notifications", "NOTICE", "PLATFORM");
            }
            ModerationLog log = new ModerationLog();
            log.setAdminId(adminId);
            log.setTargetType("NOTICE");
            log.setTargetId(logTargetId);
            log.setAction("SEND_NOTICE");
            log.setDetail("发送系统通知《" + safeTitle + "》给 " + scope + "。");
            moderationDao.insertLog(c, log);
            return recipients.size();
        });
    }
}
