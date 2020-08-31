package com.capspay.model.common;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "User_Preference_Page_View")
public class UserPreferencePageView implements Serializable {

	private static final long serialVersionUID = 5355877885374279230L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "User_Preference_Page_View_Id")
	private Integer userPreferencePageViewId;

	@Column(name = "Eor_Id")
	private Integer eorId;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Is_Default")
	private Integer isDefault;

	@Column(name = "View_Name")
	private String viewName;
	
	@Column(name = "Page_View_Type")
	private String pageViewType;
	
	@Column(name = "Page_View_Columns")
	private String pageViewColumns;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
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