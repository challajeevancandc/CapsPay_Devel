package com.capspay.dto.common;

import java.io.Serializable;
import java.util.Date;

public class UserPreferencePageViewDto implements Serializable {

	private static final long serialVersionUID = -3623947825866113386L;

	private Integer userPreferencePageViewId;
	private Integer eorId;
	private Integer updateUser;
	private Integer isDefault;
	private String viewName;
	private String pageViewType;
	private String pageViewColumns;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;

	public Integer getUserPreferencePageViewId() {
		return userPreferencePageViewId;
	}

	public void setUserPreferencePageViewId(Integer userPreferencePageViewId) {
		this.userPreferencePageViewId = userPreferencePageViewId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getIsDefault() {
		return isDefault;
	}

	public void setIsDefault(Integer isDefault) {
		this.isDefault = isDefault;
	}

	public String getViewName() {
		return viewName;
	}

	public void setViewName(String viewName) {
		this.viewName = viewName;
	}

	public String getPageViewType() {
		return pageViewType;
	}

	public void setPageViewType(String pageViewType) {
		this.pageViewType = pageViewType;
	}

	public String getPageViewColumns() {
		return pageViewColumns;
	}

	public void setPageViewColumns(String pageViewColumns) {
		this.pageViewColumns = pageViewColumns;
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

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

}