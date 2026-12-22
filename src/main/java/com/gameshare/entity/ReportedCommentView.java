package com.gameshare.entity;

import java.util.ArrayList;
import java.util.List;

/** 审核后台按评论聚合的待处理举报。 */
public class ReportedCommentView {
    private Comment comment;
    private long postId;
    private String postTitle;
    private List<CommentReport> reports = new ArrayList<>();

    public Comment getComment() {
        return comment;
    }

    public void setComment(Comment comment) {
        this.comment = comment;
    }

    public long getPostId() {
        return postId;
    }

    public void setPostId(long postId) {
        this.postId = postId;
    }

    public String getPostTitle() {
        return postTitle;
    }

    public void setPostTitle(String postTitle) {
        this.postTitle = postTitle;
    }

    public List<CommentReport> getReports() {
        return reports;
    }

    public void setReports(List<CommentReport> reports) {
        this.reports = reports;
    }

}
