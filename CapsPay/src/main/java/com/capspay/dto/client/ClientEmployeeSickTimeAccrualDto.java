package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;

public class ClientEmployeeSickTimeAccrualDto implements Serializable {

	private static final long serialVersionUID = 5273530433707037585L;

	private Integer clientEmployeeSickTimeAccrualId;
	private Integer sickTimeAccrualRuleId;
	private Integer clientId;
	private Integer eorEmployeeId;
	private String ssn;
	private String lastName;
	private String firstName;
	private String employeeType;
	private String corporationName;
	private String ruleName;
	private Integer maximumAccrualPerYear;
	private Integer isApplySickTime;
	private Integer availableBalanceCap;
	private Integer frontLoadHours;
	private Integer deleted = 0;
	private Integer updateUser;
	private String userId;
	private Date updateDatetime;
	private Integer updateCount = 0;
	private Integer isForceEligibility = 0;

	public Integer getClientEmployeeSickTimeAccrualId() {
		return clientEmployeeSickTimeAccrualId;
	}

	public void setClientEmployeeSickTimeAccrualId(Integer clientEmployeeSickTimeAccrualId) {
		this.clientEmployeeSickTimeAccrualId = clientEmployeeSickTimeAccrualId;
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

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public String getLastName() {
		return lastName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public String getFirstName() {
		return firstName;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public String getEmployeeType() {
		return employeeType;
	}

	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}

	public String getCorporationName() {
		return corporationName;
	}

	public void setCorporationName(String corporationName) {
		this.corporationName = corporationName;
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

	public Integer getIsApplySickTime() {
		return isApplySickTime;
	}

	public void setIsApplySickTime(Integer isApplySickTime) {
		this.isApplySickTime = isApplySickTime;
	}

	public Integer getAvailableBalanceCap() {
		return availableBalanceCap;
	}

	public void setAvailableBalanceCap(Integer availableBalanceCap) {
		this.availableBalanceCap = availableBalanceCap;
	}

	public Integer getFrontLoadHours() {
		return frontLoadHours;
	}

	public void setFrontLoadHours(Integer frontLoadHours) {
		this.frontLoadHours = frontLoadHours;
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

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getIsForceEligibility() {
		return isForceEligibility;
	}

	public void setIsForceEligibility(Integer isForceEligibility) {
		this.isForceEligibility = isForceEligibility;
	}

}
