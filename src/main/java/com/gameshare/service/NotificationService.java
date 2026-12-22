package com.gameshare.service;

import com.gameshare.dao.NotificationDao;
import com.gameshare.dao.UserDao;
import com.gameshare.entity.Notification;
import com.gameshare.entity.Page;
import com.gameshare.entity.User;
import com.gameshare.util.BizException;
import com.gameshare.util.Database;
import com.gameshare.util.ValidationUtil;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

/** 通知中心：平台通知与互动通知统一写入 notifications，并生成站内跳转链接。 */
public class NotificationService {
    private final NotificationDao notificationDao = new NotificationDao();
    private final UserDao userDao = new UserDao();

    private static String clip(String text, int max) {
        if (text == null) {
            return "";
        }
        return text.length() <= max ? text : text.substring(0, max);
    }

    public long create(Connection c, long userId, Long actorId, String category, String type,
                       String title, String content, String linkUrl, String bizType, String bizId)
            throws SQLException {
        Notification n = new Notification();
        n.setUserId(userId);
        n.setActorId(actorId);
        n.setCategory(category);
        n.setType(type);
        n.setTitle(clip(title, 100));
        n.setContent(clip(content, 500));
        n.setLinkUrl(clip(linkUrl, 255));
        n.setBizType(bizType);
        n.setBizId(bizId);
        return notificationDao.insert(c, n);
    }

    private String actorName(Connection c, long actorId) throws SQLException {
        User actor = userDao.findById(c, actorId);
        return actor == null ? "一位玩家" : actor.getNickname();
    }

    public void postLiked(Connection c, long authorId, long actorId, long postId, String postTitle)
            throws SQLException {
        if (authorId == actorId) {
            return;
        }
        create(c, authorId, actorId, "INTERACTION", "POST_LIKED", "你的帖子收到了新的点赞",
                actorName(c, actorId) + " 赞了你的帖子《" + postTitle + "》。",
                "/post?id=" + postId, "POST", String.valueOf(postId));
    }

    public void postCommented(Connection c, long authorId, long actorId, long postId, String postTitle,
                              long commentId, String commentContent) throws SQLException {
        if (authorId == actorId) {
            return;
        }
        create(c, authorId, actorId, "INTERACTION", "POST_COMMENT", "你的帖子收到了新评论",
                actorName(c, actorId) + " 评论了《" + postTitle + "》：" + ValidationUtil.truncate(commentContent, 60),
                "/post?id=" + postId + "#comment-" + commentId, "COMMENT", String.valueOf(commentId));
    }

    public void commentReplied(Connection c, long parentAuthorId, long actorId, long postId,
                               long commentId, String replyContent) throws SQLException {
        if (parentAuthorId == actorId) {
            return;
        }
        create(c, parentAuthorId, actorId, "INTERACTION", "COMMENT_REPLY", "有人回复了你的评论",
                actorName(c, actorId) + " 回复了你：" + ValidationUtil.truncate(replyContent, 60),
                "/post?id=" + postId + "#comment-" + commentId, "COMMENT", String.valueOf(commentId));
    }

    public void newFollower(Connection c, long followeeId, long followerId) throws SQLException {
        if (followeeId == followerId) {
            return;
        }
        create(c, followeeId, followerId, "INTERACTION", "NEW_FOLLOWER", "你有了一位新粉丝",
                actorName(c, followerId) + " 关注了你，去和 TA 打个招呼吧。",
                "/user?id=" + followerId, "USER", String.valueOf(followeeId));
    }

    public void postApproved(Connection c, long authorId, long postId, String postTitle) throws SQLException {
        create(c, authorId, null, "SYSTEM", "POST_APPROVED", "帖子审核通过",
                "你的帖子《" + postTitle + "》已通过审核，现在可以在社区公开展示了。",
                "/post?id=" + postId, "POST", String.valueOf(postId));
    }

    public void postRejected(Connection c, long authorId, long postId, String postTitle, String reason)
            throws SQLException {
        create(c, authorId, null, "SYSTEM", "POST_REJECTED", "帖子未通过审核",
                "你的帖子《" + postTitle + "》未通过审核，原因：" + reason + " 你可以修改后再次提交审核。",
                "/my/posts", "POST", String.valueOf(postId));
    }

    public void reportResultForPost(Connection c, long userId, String title, String content,
                                    long postId, long commentId) throws SQLException {
        create(c, userId, null, "SYSTEM", "REPORT_RESULT", title, content,
                "/post?id=" + postId + "#comment-" + commentId, "COMMENT", String.valueOf(commentId));
    }

    public void accountNotice(Connection c, long userId, String title, String content) throws SQLException {
        create(c, userId, null, "SYSTEM", "ACCOUNT_NOTICE", title, content,
                "/notifications", "ACCOUNT", String.valueOf(userId));
    }

    public void platformNotice(Connection c, long userId, String title, String content) throws SQLException {
        create(c, userId, null, "SYSTEM", "PLATFORM_NOTICE", title, content,
                "/notifications", "NOTICE", "PLATFORM");
    }

    public int unreadCount(long userId) {
        if (userId <= 0) {
            return 0;
        }
        return Database.read(c -> notificationDao.countUnread(c, userId));
    }

    public Page<Notification> list(long userId, String category, boolean unreadOnly, int page, int pageSize) {
        return Database.read(c -> {
            long total = notificationDao.countForUser(c, userId, category, unreadOnly);
            int totalPages = (int) Math.ceil((double) total / pageSize);
            int safePage = Math.max(1, Math.min(page, Math.max(1, totalPages)));
            List<Notification> list = notificationDao.listForUser(
                    c, userId, category, unreadOnly, pageSize, (safePage - 1) * pageSize);
            return new Page<>(list, safePage, pageSize, total);
        });
    }

    public Notification open(long userId, long notificationId) {
        return Database.tx(c -> {
            Notification n = notificationDao.findByIdForUser(c, notificationId, userId);
            if (n == null) {
                throw new BizException("通知不存在或已被删除");
            }
            if (!n.isRead()) {
                notificationDao.markRead(c, notificationId, userId);
                n.setRead(true);
            }
            return n;
        });
    }

    public int markAllRead(long userId) {
        return Database.tx(c -> notificationDao.markAllRead(c, userId));
    }
}
