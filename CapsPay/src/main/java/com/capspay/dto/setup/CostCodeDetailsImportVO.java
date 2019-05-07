package com.capspay.dto.setup;

public class CostCodeDetailsImportVO {

	private Integer costGroupDetailId;
	private Integer costGroupId;
	private String tk1Value;
	private String description;
	private String categoryType;
	private Integer updateCount;
	private Integer updateUser;
	private String accountType;
	private Integer eorId;
	private String costGroup;
	
	public Integer getCostGroupDetailId() {
		return costGroupDetailId;
	}
	public void setCostGroupDetailId(Integer costGroupDetailId) {
		this.costGroupDetailId = costGroupDetailId;
	}
	public Integer getCostGroupId() {
		return costGroupId;
	}
	public void setCostGroupId(Integer costGroupId) {
		this.costGroupId = costGroupId;
	}
	public String getTk1Value() {
		return tk1Value;
	}
	public void setTk1Value(String tk1Value) {
		this.tk1Value = tk1Value;
	}
	public String getDescription() {
		return description;
	}
	public void setDescription(String description) {
		this.description = description;
	}
	public String getCategoryType() {
		return categoryType;
	}
	public void setCategoryType(String categoryType) {
		this.categoryType = categoryType;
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
	public String getAccountType() {
		return accountType;
	}
	public void setAccountType(String accountType) {
		this.accountType = accountType;
	}
	public Integer getEorId() {
		return eorId;
	}
	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}
	public String getCostGroup() {
		return costGroup;
	}
	public void setCostGroup(String costGroup) {
		this.costGroup = costGroup;
	}
	
}