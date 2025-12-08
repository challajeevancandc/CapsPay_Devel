package com.capspay.dto.common;

import java.io.Serializable;

public class PaginationDto implements Serializable {

    private static final long serialVersionUID = 7912828398062890345L;

    private int totalRecords;
    private int totalPages;
    private int page;
    private int pageSize;

    public int getTotalRecords() {
        return totalRecords;
    }

    public void setTotalRecords(int totalRecords) {
        this.totalRecords = totalRecords;
    }

    public int getTotalPages() {
        return totalPages;
    }

    public void setTotalPages(int totalPages) {
        this.totalPages = totalPages;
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

    @Override
    public String toString() {
        final StringBuilder sb = new StringBuilder("PaginationDto{");
        sb.append("totalRecords=").append(totalRecords);
        sb.append(", totalPages=").append(totalPages);
        sb.append(", page=").append(page);
        sb.append(", pageSize=").append(pageSize);
        sb.append('}');
        return sb.toString();
    }
}