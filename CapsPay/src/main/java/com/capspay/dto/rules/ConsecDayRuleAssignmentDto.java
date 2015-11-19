package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

/**
 * @author apuppala
 *
 */
public class ConsecDayRuleAssignmentDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long consecutiveDayRuleAssignmentId;
	private Long contractId;
	private String dayType;
	private String workStatusDescription;
	private String dayNumber;
	private String dayOfWeek;
	private Long contractUnionId;
	private Long contractUnionScheduleId;
	private Long contractUnionScheduleOccupationId;
	private String contractType;
	private String workZone;
	private String prod;
	private String budget;
	private String projectCategory;
	private String projectSpecialRule;
	private Long consecutiveDayRuleId;
	private Integer deleted = 0;
	private Date updateDatetime = new Date();
	private Integer updateCount = 0;
	private Long updateUser;
	private String userId;

	private String unionId;
	private String scheduleName;
	private String occupationCode;
	private String consecutiveDayRuleName;
	private String consecutiveDayRuleDescription;

	public Long getConsecutiveDayRuleAssignmentId() {
		return consecutiveDayRuleAssignmentId;
	}

	public void setConsecutiveDayRuleAssignmentId(Long consecutiveDayRuleAssignmentId) {
		this.consecutiveDayRuleAssignmentId = consecutiveDayRuleAssignmentId;
	}

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
		this.contractId = contractId;
	}

	public String getDayType() {
		return dayType;
	}

	public void setDayType(String dayType) {
		this.dayType = dayType;
	}

	public String getWorkStatusDescription() {
		return workStatusDescription;
	}

	public void setWorkStatusDescription(String workStatusDescription) {
		this.workStatusDescription = workStatusDescription;
	}

	public String getDayNumber() {
		return dayNumber;
	}

	public void setDayNumber(String dayNumber) {
		this.dayNumber = dayNumber;
	}

	public String getDayOfWeek() {
		return dayOfWeek;
	}

	public void setDayOfWeek(String dayOfWeek) {
		this.dayOfWeek = dayOfWeek;
	}

	public Long getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Long contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Long getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Long contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public Long getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(Long contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

	public String getWorkZone() {
		return workZone;
	}

	public void setWorkZone(String workZone) {
		this.workZone = workZone;
	}

	public String getProd() {
		return prod;
	}

	public void setProd(String prod) {
		this.prod = prod;
	}

	public String getBudget() {
		return budget;
	}

	public void setBudget(String budget) {
		this.budget = budget;
	}

	public String getProjectCategory() {
		return projectCategory;
	}

	public void setProjectCategory(String projectCategory) {
		this.projectCategory = projectCategory;
	}

	public String getProjectSpecialRule() {
		return projectSpecialRule;
	}

	public void setProjectSpecialRule(String projectSpecialRule) {
		this.projectSpecialRule = projectSpecialRule;
	}

	public Long getConsecutiveDayRuleId() {
		return consecutiveDayRuleId;
	}

	public void setConsecutiveDayRuleId(Long consecutiveDayRuleId) {
		this.consecutiveDayRuleId = consecutiveDayRuleId;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public String getScheduleName() {
		return scheduleName;
	}

	public void setScheduleName(String scheduleName) {
		this.scheduleName = scheduleName;
	}

	public String getOccupationCode() {
		return occupationCode;
	}

	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public String getConsecutiveDayRuleName() {
		return consecutiveDayRuleName;
	}

	public void setConsecutiveDayRuleName(String consecutiveDayRuleName) {
		this.consecutiveDayRuleName = consecutiveDayRuleName;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getConsecutiveDayRuleDescription() {
		return consecutiveDayRuleDescription;
	}

	public void setConsecutiveDayRuleDescription(
			String consecutiveDayRuleDescription) {
		this.consecutiveDayRuleDescription = consecutiveDayRuleDescription;
	}

}
