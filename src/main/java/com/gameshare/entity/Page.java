package com.gameshare.entity;

import java.util.ArrayList;
import java.util.List;

/** 通用分页结果，供 JSP 分页片段使用。 */
public class Page<T> {
    private List<T> items = new ArrayList<>();
    private int page;
    private int pageSize;
    private long totalItems;
    private int totalPages;

    public Page() {
    }

    public Page(List<T> items, int page, int pageSize, long totalItems) {
        this.items = items == null ? new ArrayList<>() : items;
        this.pageSize = pageSize;
        this.totalItems = totalItems;
        this.totalPages = pageSize <= 0 ? 0 : (int) Math.ceil((double) totalItems / pageSize);
        this.page = Math.max(1, Math.min(page, Math.max(1, this.totalPages)));
    }

    public List<T> getItems() {
        return items;
    }

    public void setItems(List<T> items) {
        this.items = items;
    }

    public int getPage() {
        return page;
    }

    public void setPage(int page) {
        this.page = page;
    }

    public int getPageSize() {
        return pageSize;
    }

    public void setPageSize(int pageSize) {
        this.pageSize = pageSize;
    }

    public long getTotalItems() {
        return totalItems;
    }

    public void setTotalItems(long totalItems) {
        this.totalItems = totalItems;
    }

    public int getTotalPages() {
        return totalPages;
    }

    public int getPrevPage() {
        return Math.max(1, page - 1);
    }

    public int getNextPage() {
        return Math.min(Math.max(1, totalPages), page + 1);
    }

    public boolean isHasPrev() {
        return page > 1;
    }

    public boolean isHasNext() {
        return page < totalPages;
    }
}
