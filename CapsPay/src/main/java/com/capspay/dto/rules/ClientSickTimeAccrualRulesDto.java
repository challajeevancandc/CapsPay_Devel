package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

public class ClientSickTimeAccrualRulesDto implements Serializable {

	private static final long serialVersionUID = -6726477705757946977L;

	private Integer clientSickTimeAccrualRuleId;
	private Integer sickTimeAccrualRuleId;
	private Integer clientId;
	private String ruleName;
	private Integer maximumAccrualPerYear;
	private Integer deleted = 0;
	private Integer updateUser;
	private String userId;
	private Date updateDatetime;
	private Integer updateCount = 0;

	public Integer getClientSickTimeAccrualRuleId() {
		return clientSickTimeAccrualRuleId;
	}

	public void setClientSickTimeAccrualRuleId(Integer clientSickTimeAccrualRuleId) {
		this.clientSickTimeAccrualRuleId = clientSickTimeAccrualRuleId;
	}

	public Integer getSickTimeAccrualRuleId() {
		return sickTimeAccrualRuleId;
	}

	public void setSickTimeAccrualRuleId(Integer sickTimeAccrualRuleId) {
		this.sickTimeAccrualRuleId = sickTimeAccrualRuleId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getRuleName() {
		return ruleName;
	}

	public void setRuleName(String ruleName) {
		this.ruleName = ruleName;
	}

	public Integer getMaximumAccrualPerYear() {
		return maximumAccrualPerYear;
	}

	public void setMaximumAccrualPerYear(Integer maximumAccrualPerYear) {
		this.maximumAccrualPerYear = maximumAccrualPerYear;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

}
