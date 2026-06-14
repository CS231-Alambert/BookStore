package com.bookstore.util;

import java.util.List;

public class PageUtil<T> {
    private int pageSize;
    private int currentPage;
    private int totalCount;
    private List<T> data;

    public PageUtil(int pageSize, int currentPage, int totalCount, List<T> data) {
        this.pageSize = pageSize > 0 ? pageSize : 5;
        this.currentPage = currentPage > 0 ? currentPage : 1;
        this.totalCount = totalCount;
        this.data = data;
    }

    public int getTotalPages() {
        return (int) Math.ceil((double) totalCount / pageSize);
    }

    public boolean hasPrev() { return currentPage > 1; }
    public boolean hasNext() { return currentPage < getTotalPages(); }
    public int getPrevPage() { return hasPrev() ? currentPage - 1 : 1; }
    public int getNextPage() { return hasNext() ? currentPage + 1 : getTotalPages(); }

    // Getters and Setters
    public int getPageSize() { return pageSize; }
    public void setPageSize(int pageSize) { this.pageSize = pageSize; }
    public int getCurrentPage() { return currentPage; }
    public void setCurrentPage(int currentPage) { this.currentPage = currentPage; }
    public int getTotalCount() { return totalCount; }
    public void setTotalCount(int totalCount) { this.totalCount = totalCount; }
    public List<T> getData() { return data; }
    public void setData(List<T> data) { this.data = data; }
}