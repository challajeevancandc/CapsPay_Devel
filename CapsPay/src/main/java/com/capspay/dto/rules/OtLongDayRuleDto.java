package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

public class OtLongDayRuleDto implements Serializable {

	private static final long serialVersionUID = 8711618636155717382L;

	private Integer otLongDayRuleId;
	private String longDayName;
	private String description;
	private Double numberOfHours;
	private Double penaltyStartHours;
	private Integer elapsedHours;
	private Integer includeTravel;
	private Integer replaceHoursAfterPenalty;
	private Integer isActive;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private Boolean success = false;
	
	List<OtLongDayRuleDetailDto> otLongDayRuleDetailDtoList;


	public Integer getOtLongDayRuleId() {
		return otLongDayRuleId;
	}

	public void setOtLongDayRuleId(Integer otLongDayRuleId) {
		this.otLongDayRuleId = otLongDayRuleId;
	}

	public String getLongDayName() {
		return longDayName;
	}

	public void setLongDayName(String longDayName) {
		this.longDayName = longDayName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Double getNumberOfHours() {
		return numberOfHours;
	}

	public void setNumberOfHours(Double numberOfHours) {
		this.numberOfHours = numberOfHours;
	}

	public Double getPenaltyStartHours() {
		return penaltyStartHours;
	}

	public void setPenaltyStartHours(Double penaltyStartHours) {
		this.penaltyStartHours = penaltyStartHours;
	}

	public Integer getElapsedHours() {
		return elapsedHours;
	}

	public void setElapsedHours(Integer elapsedHours) {
		this.elapsedHours = elapsedHours;
	}

	public Integer getIncludeTravel() {
		return includeTravel;
	}

	public void setIncludeTravel(Integer includeTravel) {
		this.includeTravel = includeTravel;
	}

	public Integer getReplaceHoursAfterPenalty() {
		return replaceHoursAfterPenalty;
	}

	public void setReplaceHoursAfterPenalty(Integer replaceHoursAfterPenalty) {
		this.replaceHoursAfterPenalty = replaceHoursAfterPenalty;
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

	public List<OtLongDayRuleDetailDto> getOtLongDayRuleDetailDtoList() {
		return otLongDayRuleDetailDtoList;
	}

	public void setOtLongDayRuleDetailDtoList(List<OtLongDayRuleDetailDto> otLongDayRuleDetailDtoList) {
		this.otLongDayRuleDetailDtoList = otLongDayRuleDetailDtoList;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

}
