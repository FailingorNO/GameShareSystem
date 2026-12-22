package com.gameshare.entity;

public class DashboardStats {
    private long userCount;
    private long normalUserCount;
    private long activeUserCount;
    private long postCount;
    private long approvedPostCount;
    private long pendingPostCount;
    private long pendingReportCount;
    private long pendingReportCommentCount;
    private long commentCount;
    private long orderCount;
    private long todayPosts;
    private long todayComments;
    private long todayNewUsers;

    public long getUserCount() {
        return userCount;
    }

    public void setUserCount(long userCount) {
        this.userCount = userCount;
    }

    public long getNormalUserCount() {
        return normalUserCount;
    }

    public void setNormalUserCount(long normalUserCount) {
        this.normalUserCount = normalUserCount;
    }

    public long getActiveUserCount() {
        return activeUserCount;
    }

    public void setActiveUserCount(long activeUserCount) {
        this.activeUserCount = activeUserCount;
    }

    public long getPostCount() {
        return postCount;
    }

    public void setPostCount(long postCount) {
        this.postCount = postCount;
    }

    public long getApprovedPostCount() {
        return approvedPostCount;
    }

    public void setApprovedPostCount(long approvedPostCount) {
        this.approvedPostCount = approvedPostCount;
    }

    public long getPendingPostCount() {
        return pendingPostCount;
    }

    public void setPendingPostCount(long pendingPostCount) {
        this.pendingPostCount = pendingPostCount;
    }

    public long getPendingReportCount() {
        return pendingReportCount;
    }

    public void setPendingReportCount(long pendingReportCount) {
        this.pendingReportCount = pendingReportCount;
    }

    public long getPendingReportCommentCount() {
        return pendingReportCommentCount;
    }

    public void setPendingReportCommentCount(long pendingReportCommentCount) {
        this.pendingReportCommentCount = pendingReportCommentCount;
    }

    public long getCommentCount() {
        return commentCount;
    }

    public void setCommentCount(long commentCount) {
        this.commentCount = commentCount;
    }

    public long getOrderCount() {
        return orderCount;
    }

    public void setOrderCount(long orderCount) {
        this.orderCount = orderCount;
    }

    public long getTodayPosts() {
        return todayPosts;
    }

    public void setTodayPosts(long todayPosts) {
        this.todayPosts = todayPosts;
    }

    public long getTodayComments() {
        return todayComments;
    }

    public void setTodayComments(long todayComments) {
        this.todayComments = todayComments;
    }

    public long getTodayNewUsers() {
        return todayNewUsers;
    }

    public void setTodayNewUsers(long todayNewUsers) {
        this.todayNewUsers = todayNewUsers;
    }

    public long getPendingModerationCount() {
        return pendingPostCount + pendingReportCommentCount;
    }
}
