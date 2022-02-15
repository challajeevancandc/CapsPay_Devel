package com.capspay.dto.rules;

import java.io.Serializable;
//import java.math.BigDecimal;
import java.util.Date;

public class PoolEmployeeSickTimeAccrualDto implements Serializable {

	private static final long serialVersionUID = 2425831287860841264L;

	private Integer poolEmployeeSickTimeAccrualId;
	private Integer eorEmployeeId;
	private Integer clientSickTimePoolId;
	private Integer sickTimeAccrualRuleId;
	private String ssn;
	private String lastName;
	private String firstName;
	private Integer maximumAccrualPerYear;
	private Integer isApplySickTime;
	private Integer availableBalanceCap;
	private Integer frontLoadHours;
	private Integer deleted = 0;
	private Integer updateUser;
	private Date updateDatetime;
	private Integer updateCount = 0;
	private Integer isForceEligibility = 0;
	private String ruleName;
	
	public Integer getPoolEmployeeSickTimeAccrualId() {
		return poolEmployeeSickTimeAccrualId;
	}
	public void setPoolEmployeeSickTimeAccrualId(Integer poolEmployeeSickTimeAccrualId) {
		this.poolEmployeeSickTimeAccrualId = poolEmployeeSickTimeAccrualId;
	}
	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}
	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}
	public Integer getClientSickTimePoolId() {
		return clientSickTimePoolId;
	}
	public void setClientSickTimePoolId(Integer clientSickTimePoolId) {
		this.clientSickTimePoolId = clientSickTimePoolId;
	}
	public Integer getSickTimeAccrualRuleId() {
		return sickTimeAccrualRuleId;
	}
	public void setSickTimeAccrualRuleId(Integer sickTimeAccrualRuleId) {
		this.sickTimeAccrualRuleId = sickTimeAccrualRuleId;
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
	public String getRuleName() {
		return ruleName;
	}
	public void setRuleName(String ruleName) {
		this.ruleName = ruleName;
	}
}