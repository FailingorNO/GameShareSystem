package com.gameshare.service;

import com.gameshare.dao.CommentDao;
import com.gameshare.dao.ModerationDao;
import com.gameshare.dao.PostDao;
import com.gameshare.dao.UserDao;
import com.gameshare.entity.Comment;
import com.gameshare.entity.CommentView;
import com.gameshare.entity.Page;
import com.gameshare.entity.Post;
import com.gameshare.entity.User;
import com.gameshare.util.BizException;
import com.gameshare.util.Database;
import com.gameshare.util.ValidationUtil;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/** 评论、楼中楼回复、评论点赞与举报。评论发表无需审核，被举报后进入后台人工复核。 */
public class CommentService {
    public static final Set<String> REPORT_REASONS = Set.of("SPAM", "ABUSE", "ILLEGAL", "SPOILER", "OTHER");
    private static final DateTimeFormatter BAN_TIME_FORMAT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    private final CommentDao commentDao = new CommentDao();
    private final PostDao postDao = new PostDao();
    private final UserDao userDao = new UserDao();
    private final ModerationDao moderationDao = new ModerationDao();
    private final NotificationService notificationService = new NotificationService();

    public Page<CommentView> listThreads(long postId, long viewerId, int page, int pageSize) {
        return Database.read(c -> {
            long total = commentDao.countTopLevel(c, postId);
            int totalPages = (int) Math.ceil((double) total / pageSize);
            int safePage = Math.max(1, Math.min(page, Math.max(1, totalPages)));
            List<Comment> roots = commentDao.listTopLevel(c, postId, viewerId, pageSize, (safePage - 1) * pageSize);
            Map<Long, CommentView> views = new LinkedHashMap<>();
            List<Long> rootIds = new ArrayList<>();
            for (Comment root : roots) {
                views.put(root.getId(), new CommentView(root));
                rootIds.add(root.getId());
            }
            List<Comment> replies = commentDao.listReplies(c, postId, rootIds, viewerId);
            for (Comment reply : replies) {
                CommentView view = views.get(reply.getRootId());
                if (view != null) {
                    view.getReplies().add(reply);
                }
            }
            return new Page<>(new ArrayList<>(views.values()), safePage, pageSize, total);
        });
    }

    /** 发表评论或回复；parentId 为空表示顶层评论。 */
    public long addComment(long userId, long postId, String rawContent, Long parentId) {
        String content = ValidationUtil.trim(rawContent);
        if (content.isEmpty()) {
            throw new BizException("评论内容不能为空");
        }
        if (content.length() > 500) {
            throw new BizException("评论最多 500 个字符");
        }
        return Database.tx(c -> {
            User actor = userDao.findById(c, userId);
            if (actor == null || !"ACTIVE".equals(actor.getStatus())) {
                throw new BizException("登录状态已失效，请重新登录");
            }
            if (actor.getCommentBannedUntil() != null
                    && actor.getCommentBannedUntil().isAfter(LocalDateTime.now())) {
                throw new BizException("你的评论权限已被暂停至 "
                        + actor.getCommentBannedUntil().format(BAN_TIME_FORMAT) + "，暂时无法发表评论");
            }
            Post post = postDao.lockById(c, postId);
            if (post == null || post.getDeletedAt() != null || !post.isApproved()) {
                throw new BizException("帖子不存在或暂未公开展示，无法评论");
            }
            Long rootId = null;
            Long replyToUserId = null;
            if (parentId != null) {
                Comment parent = commentDao.lockById(c, parentId);
                if (parent == null || parent.getPostId() != postId) {
                    throw new BizException("要回复的评论不存在");
                }
                if ("REMOVED".equals(parent.getStatus())) {
                    throw new BizException("该评论已被移除，无法继续回复");
                }
                rootId = parent.getRootId() != null ? parent.getRootId() : parent.getId();
                replyToUserId = parent.getUserId();
            }
            Comment cm = new Comment();
            cm.setPostId(postId);
            cm.setUserId(userId);
            cm.setRootId(rootId);
            cm.setParentId(parentId);
            cm.setReplyToUserId(replyToUserId);
            cm.setContent(content);
            long id = commentDao.insert(c, cm);
            postDao.adjustCommentCount(c, postId, 1);
            if (parentId == null) {
                notificationService.postCommented(c, post.getUserId(), userId, postId, post.getTitle(), id, content);
            } else {
                notificationService.commentReplied(c, replyToUserId, userId, postId, id, content);
            }
            return id;
        });
    }

    public void toggleLike(long userId, long commentId) {
        Database.tx(c -> {
            Comment cm = commentDao.lockById(c, commentId);
            if (cm == null || "REMOVED".equals(cm.getStatus())) {
                throw new BizException("评论不存在或已被移除");
            }
            Post post = postDao.findById(c, cm.getPostId());
            if (post == null || post.getDeletedAt() != null || !post.isApproved()) {
                throw new BizException("帖子不存在或暂未公开展示");
            }
            if (cm.getUserId() == userId) {
                throw new BizException("不能给自己的评论点赞哦");
            }
            if (commentDao.hasLike(c, commentId, userId)) {
                int removed = commentDao.deleteLike(c, commentId, userId);
                if (removed > 0) {
                    commentDao.adjustLikeCount(c, commentId, -1);
                }
            } else {
                int added = commentDao.insertLike(c, commentId, userId);
                if (added > 0) {
                    commentDao.adjustLikeCount(c, commentId, 1);
                }
            }
            return null;
        });
    }

    public void reportComment(long reporterId, long commentId, String reasonCode, String rawDetail) {
        String reason = ValidationUtil.trim(reasonCode).toUpperCase();
        if (!REPORT_REASONS.contains(reason)) {
            throw new BizException("请选择有效的举报原因");
        }
        String detail = ValidationUtil.trim(rawDetail);
        if (detail.length() > 300) {
            throw new BizException("补充说明最多 300 个字符");
        }
        Database.tx(c -> {
            Comment cm = commentDao.lockById(c, commentId);
            if (cm == null || "REMOVED".equals(cm.getStatus())) {
                throw new BizException("评论不存在或已被移除");
            }
            if (cm.getUserId() == reporterId) {
                throw new BizException("不能举报自己的评论");
            }
            Post post = postDao.findById(c, cm.getPostId());
            if (post == null || post.getDeletedAt() != null || !post.isApproved()) {
                throw new BizException("帖子不存在或暂未公开展示");
            }
            User reporter = userDao.findById(c, reporterId);
            if (reporter == null || !"ACTIVE".equals(reporter.getStatus())) {
                throw new BizException("登录状态已失效，请重新登录");
            }
            if (moderationDao.hasReported(c, commentId, reporterId)) {
                throw new BizException("你已经举报过这条评论，请耐心等待管理员处理");
            }
            moderationDao.insertReport(c, commentId, reporterId, reason, detail);
            return null;
        });
    }
}
