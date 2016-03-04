package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class CostGroupDto implements Serializable {


	private static final long serialVersionUID = 4308930145953730965L;

	private Integer costGroupId;
	private Integer eorId;
	private String costGroup;
	private String description;
	private String accountType;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private Integer isCopyCostGroup = 0;
	private Integer oldCostGroupId;
//	private List<CostGroupDetailDto> costGroupDetails;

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

	public String getAccountType() {
		return accountType;
	}

	public void setAccountType(String accountType) {
		this.accountType = accountType;
	}
	
	public String getCostGroup() {
		return costGroup;
	}

	public void setCostGroup(String costGroup) {
		this.costGroup = costGroup;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getIsCopyCostGroup() {
		return isCopyCostGroup;
	}

	public void setIsCopyCostGroup(Integer isCopyCostGroup) {
		this.isCopyCostGroup = isCopyCostGroup;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getOldCostGroupId() {
		return oldCostGroupId;
	}

	public void setOldCostGroupId(Integer oldCostGroupId) {
		this.oldCostGroupId = oldCostGroupId;
	}

//	public List<CostGroupDetailDto> getCostGroupDetails() {
//		return costGroupDetails;
//	}
//
//	public void setCostGroupDetails(List<CostGroupDetailDto> costGroupDetails) {
//		this.costGroupDetails = costGroupDetails;
//	}

}
