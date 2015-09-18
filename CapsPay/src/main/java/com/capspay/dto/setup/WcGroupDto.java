package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class WcGroupDto implements Serializable {

	private static final long serialVersionUID = -1786620535262964143L;

	private Long wcGroupId;
	
	private String wcGroup;
	
	private String description;
	
	private Integer isOtPremium;
	
	private Integer isExcludeCorp;
	
	private Double expenseRatio;
	
	private String expenseGlAccount;
	
	private String liableGlAccount;
	
	private String revenueGlAccount;
	
	private Integer isActive;
	
	private Integer deleted = 0;
	
	private Integer updateCount = 0;
	
	private Date updateDatetime;
	
	private Long updateUser;
	
	private String wcGroupDesc;
	
	private String message = "";
	

	public Long getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Long wcGroupId) {
		this.wcGroupId = wcGroupId;
	}

	public String getWcGroup() {
		return wcGroup;
	}

	public void setWcGroup(String wcGroup) {
		this.wcGroup = wcGroup;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getIsOtPremium() {
		return isOtPremium;
	}

	public void setIsOtPremium(Integer isOtPremium) {
		this.isOtPremium = isOtPremium;
	}

	public Integer getIsExcludeCorp() {
		return isExcludeCorp;
	}

	public void setIsExcludeCorp(Integer isExcludeCorp) {
		this.isExcludeCorp = isExcludeCorp;
	}


	public Double getExpenseRatio() {
		return expenseRatio;
	}

	public void setExpenseRatio(Double expenseRatio) {
		this.expenseRatio = expenseRatio;
	}

	public String getExpenseGlAccount() {
		return expenseGlAccount;
	}

	public void setExpenseGlAccount(String expenseGlAccount) {
		this.expenseGlAccount = expenseGlAccount;
	}

	public String getLiableGlAccount() {
		return liableGlAccount;
	}

	public void setLiableGlAccount(String liableGlAccount) {
		this.liableGlAccount = liableGlAccount;
	}

	public String getRevenueGlAccount() {
		return revenueGlAccount;
	}

	public void setRevenueGlAccount(String revenueGlAccount) {
		this.revenueGlAccount = revenueGlAccount;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public String getWcGroupDesc() {
		return wcGroupDesc;
	}

	public void setWcGroupDesc(String wcGroupDesc) {
		this.wcGroupDesc = wcGroupDesc;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	

}
