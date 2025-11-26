package com.capspay.dto.eor;

import java.io.Serializable;

public class EorSearchRequestDto implements Serializable {

    private static final long serialVersionUID = -2363936009394073894L;

    private Integer clientId;
    private String search;
    private Integer page;
    private Integer rows;
    private Integer offset;

    public Integer getClientId() {
        return clientId;
    }

    public void setClientId(Integer clientId) {
        this.clientId = clientId;
    }

    public String getSearch() {
        return search;
    }

    public void setSearch(String search) {
        this.search = search;
    }

    public Integer getPage() {
        return page;
    }

    public void setPage(Integer page) {
        this.page = page;
    }

    public Integer getRows() {
        return rows;
    }

    public void setRows(Integer rows) {
        this.rows = rows;
    }

    public Integer getOffset() {
        return offset;
    }

    public void setOffset(Integer offset) {
        this.offset = offset;
    }

    @Override
    public String toString() {
        final StringBuilder sb = new StringBuilder("EorSearchRequestDto{");
        sb.append("clientId=").append(clientId);
        sb.append(", search='").append(search).append('\'');
        sb.append(", page=").append(page);
        sb.append(", rows=").append(rows);
        sb.append(", offset=").append(offset);
        sb.append('}');
        return sb.toString();
    }
}