package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class CostGroupDto implements Serializable {


	private static final long serialVersionUID = 4308930145953730965L;

	private Long costGroupId;
	private Long eorId;
	private String costGroup;
	private String description;
	private String accountType;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;
	private String userId;
	private boolean isCopyCostGroup = false;
//	private List<CostGroupDetailDto> costGroupDetails;

	public Long getCostGroupId() {
		return costGroupId;
	}

	public void setCostGroupId(Long costGroupId) {
		this.costGroupId = costGroupId;
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public boolean isCopyCostGroup() {
		return isCopyCostGroup;
	}

	public void setCopyCostGroup(boolean isCopyCostGroup) {
		this.isCopyCostGroup = isCopyCostGroup;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

//	public List<CostGroupDetailDto> getCostGroupDetails() {
//		return costGroupDetails;
//	}
//
//	public void setCostGroupDetails(List<CostGroupDetailDto> costGroupDetails) {
//		this.costGroupDetails = costGroupDetails;
//	}

}
