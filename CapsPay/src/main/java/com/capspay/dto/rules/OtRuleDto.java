package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

public class OtRuleDto implements Serializable {

	private static final long serialVersionUID = -2961506552294945987L;

	private Integer otRuleId;
	private String ruleName;
	private String description;
	private Integer isStandardRule;
	private Integer isActive;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private OtRuleHeaderDto otRuleHeaderDto;

	public Integer getOtRuleId() {
		return otRuleId;
	}

	public void setOtRuleId(Integer otRuleId) {
		this.otRuleId = otRuleId;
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

	public Integer getIsStandardRule() {
		return isStandardRule;
	}

	public void setIsStandardRule(Integer isStandardRule) {
		this.isStandardRule = isStandardRule;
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

	public OtRuleHeaderDto getOtRuleHeaderDto() {
		return otRuleHeaderDto;
	}

	public void setOtRuleHeaderDto(OtRuleHeaderDto otRuleHeaderDto) {
		this.otRuleHeaderDto = otRuleHeaderDto;
	}
}
