package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

public class ChangeOfDayDto implements Serializable {

	private static final long serialVersionUID = 1332949323467774241L;

	private Integer changeOfDayRuleId;
	private String ruleName;
	private String description;
	private Integer isActive;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private Boolean success = false;
	private String userId;
	
	private List<ChangeOfDayRuleDetailDto> changeOfDayRuleDetailDtoList;

	
	public Integer getChangeOfDayRuleId() {
		return changeOfDayRuleId;
	}

	public void setChangeOfDayRuleId(Integer changeOfDayRuleId) {
		this.changeOfDayRuleId = changeOfDayRuleId;
	}

	public String getRuleName() {
		return ruleName;
	}

	public void setRuleName(String ruleName) {
		this.ruleName = ruleName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

	public List<ChangeOfDayRuleDetailDto> getChangeOfDayRuleDetailDtoList() {
		return changeOfDayRuleDetailDtoList;
	}

	public void setChangeOfDayRuleDetailDtoList(List<ChangeOfDayRuleDetailDto> changeOfDayRuleDetailDtoList) {
		this.changeOfDayRuleDetailDtoList = changeOfDayRuleDetailDtoList;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

}
