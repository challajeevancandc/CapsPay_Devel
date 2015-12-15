package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class CostGroupOverHeadDto implements Serializable {

	private static final long serialVersionUID = -3460020117984565140L;

	private Integer costGroupOverheadTypeId;
	private Integer costGroupId;
	private Integer eorId;
	private Integer categoryTypeId;
	private Integer overheadTypeId;
	private String tk1Value;
	private String tk2Value;
	private String tk3Value;
	private String tk4Value;
	private String tk5Value;
	private int Deleted = 0;
	private int updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private String categoryType;
	private String overheadType;
	private String costGroup;
	private String costGroupDescription;
	private String overheadDescription;
	private String userId;

	public Integer getCostGroupOverheadTypeId() {
		return costGroupOverheadTypeId;
	}

	public void setCostGroupOverheadTypeId(Integer costGroupOverheadTypeId) {
		this.costGroupOverheadTypeId = costGroupOverheadTypeId;
	}

	public Integer getCostGroupId() {
		return costGroupId;
	}

	public void setCostGroupId(Integer costGroupId) {
		this.costGroupId = costGroupId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public Integer getCategoryTypeId() {
		return categoryTypeId;
	}

	public void setCategoryTypeId(Integer categoryTypeId) {
		this.categoryTypeId = categoryTypeId;
	}

	public Integer getOverheadTypeId() {
		return overheadTypeId;
	}

	public void setOverheadTypeId(Integer overheadTypeId) {
		this.overheadTypeId = overheadTypeId;
	}

	public String getTk1Value() {
		return tk1Value;
	}

	public void setTk1Value(String tk1Value) {
		this.tk1Value = tk1Value;
	}

	public String getTk2Value() {
		return tk2Value;
	}

	public void setTk2Value(String tk2Value) {
		this.tk2Value = tk2Value;
	}

	public String getTk3Value() {
		return tk3Value;
	}

	public void setTk3Value(String tk3Value) {
		this.tk3Value = tk3Value;
	}

	public String getTk4Value() {
		return tk4Value;
	}

	public void setTk4Value(String tk4Value) {
		this.tk4Value = tk4Value;
	}

	public String getTk5Value() {
		return tk5Value;
	}

	public void setTk5Value(String tk5Value) {
		this.tk5Value = tk5Value;
	}

	public int getDeleted() {
		return Deleted;
	}

	public void setDeleted(int deleted) {
		Deleted = deleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getCategoryType() {
		return categoryType;
	}

	public void setCategoryType(String categoryType) {
		this.categoryType = categoryType;
	}

	public String getOverheadType() {
		return overheadType;
	}

	public void setOverheadType(String overheadType) {
		this.overheadType = overheadType;
	}

	public String getCostGroup() {
		return costGroup;
	}

	public void setCostGroup(String costGroup) {
		this.costGroup = costGroup;
	}

	public String getCostGroupDescription() {
		return costGroupDescription;
	}

	public void setCostGroupDescription(String costGroupDescription) {
		this.costGroupDescription = costGroupDescription;
	}

	public String getOverheadDescription() {
		return overheadDescription;
	}

	public void setOverheadDescription(String overheadDescription) {
		this.overheadDescription = overheadDescription;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

}
