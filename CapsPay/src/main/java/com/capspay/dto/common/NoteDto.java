package com.capspay.dto.common;

import java.io.Serializable;
import java.util.Date;

public class NoteDto implements Serializable {

	private static final long serialVersionUID = -2097422378188970370L;

	private Long invoiceGroupId;
	private Integer textId;
	private String parentTable;
	private Integer parentKey;
	private Date updateDatetime;
	private String note;
	private Integer isShowOnInvoice;
	private Integer deleted;
	private Integer updateCount;
	private Integer updateUser;
	private String userId;

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public Integer getTextId() {
		return textId;
	}

	public void setTextId(Integer textId) {
		this.textId = textId;
	}

	public String getParentTable() {
		return parentTable;
	}

	public void setParentTable(String parentTable) {
		this.parentTable = parentTable;
	}

	public Integer getParentKey() {
		return parentKey;
	}

	public void setParentKey(Integer parentKey) {
		this.parentKey = parentKey;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public String getNote() {
		return note;
	}

	public void setNote(String note) {
		this.note = note;
	}

	public Integer getIsShowOnInvoice() {
		return isShowOnInvoice;
	}

	public void setIsShowOnInvoice(Integer isShowOnInvoice) {
		this.isShowOnInvoice = isShowOnInvoice;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}
}
