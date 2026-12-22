package com.gameshare.entity;

import java.util.ArrayList;
import java.util.List;

/** 一个顶层评论及其全部楼中楼回复（按时间升序）。 */
public class CommentView {
    private Comment root;
    private List<Comment> replies = new ArrayList<>();

    public CommentView() {
    }

    public CommentView(Comment root) {
        this.root = root;
    }

    public Comment getRoot() {
        return root;
    }

    public void setRoot(Comment root) {
        this.root = root;
    }

    public List<Comment> getReplies() {
        return replies;
    }

    public void setReplies(List<Comment> replies) {
        this.replies = replies;
    }

    public int getReplyCount() {
        return replies.size();
    }
}
