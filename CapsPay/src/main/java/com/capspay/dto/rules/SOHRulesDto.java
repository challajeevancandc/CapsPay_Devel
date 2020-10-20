package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

public class SOHRulesDto implements Serializable {

	private static final long serialVersionUID = 8074857767696863494L;

	private Integer sohRuleId;
	private String ruleName;
	private String description;
	private Integer isActive;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	
	private SOHRulesHeaderDto sohRulesHeaderDto;
	private String workState;
	private Long locationId;
	private String message;
	public Integer getSohRuleId() {
		return sohRuleId;
	}

	public void setSohRuleId(Integer sohRuleId) {
		this.sohRuleId = sohRuleId;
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

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public SOHRulesHeaderDto getSohRulesHeaderDto() {
		return sohRulesHeaderDto;
	}

	public void setSohRulesHeaderDto(SOHRulesHeaderDto sohRulesHeaderDto) {
		this.sohRulesHeaderDto = sohRulesHeaderDto;
	}

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

	public Long getLocationId() {
		return locationId;
	}

	public void setLocationId(Long locationId) {
		this.locationId = locationId;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}
}