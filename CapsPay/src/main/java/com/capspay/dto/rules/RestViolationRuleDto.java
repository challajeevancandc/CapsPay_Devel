package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

public class RestViolationRuleDto implements Serializable {

	private static final long serialVersionUID = 3563787167049221738L;

	private Integer restViolationRuleId;
	private String ruleName;
	private String description;
	private Integer isActive;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private Boolean success = false;
	private String userId;
	private List<RestViolationRuleDetailDto> restViolationRuleDetailDtoList;

	public Integer getRestViolationRuleId() {
		return restViolationRuleId;
	}

	public void setRestViolationRuleId(Integer restViolationRuleId) {
		this.restViolationRuleId = restViolationRuleId;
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

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public List<RestViolationRuleDetailDto> getRestViolationRuleDetailDtoList() {
		return restViolationRuleDetailDtoList;
	}

	public void setRestViolationRuleDetailDtoList(List<RestViolationRuleDetailDto> restViolationRuleDetailDtoList) {
		this.restViolationRuleDetailDtoList = restViolationRuleDetailDtoList;
	}


}
