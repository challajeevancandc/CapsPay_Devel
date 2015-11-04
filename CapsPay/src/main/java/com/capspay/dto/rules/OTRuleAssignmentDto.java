package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

/**
 * @author apuppala
 *
 */
public class OTRuleAssignmentDto implements Serializable {

	
	private static final long serialVersionUID = 1688163293854131325L;
	
	private Long otRuleAssignmentId;
	private Long contractId;
	private Long contractUnionId;
	private Date effectiveDate;
	private Long contractUnionScheduleId;
	private Long contractUnionScheduleOccupationId;
//	private Long hireLocationId;
	private String contractType;
	private String holidayCode;
	private String workZone;
	private String workState;
	private String prod;
	private String budget;
	private String projectCategory;
	private String projectSpecialRule;
	private Integer numberOfDaysWorked;
	private String dayNumber;
	private String dayOfWeek;
	private String dayType;
	private String workStatusDescription;
	private Long otRuleId;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime = new Date();
	private Long updateUser;
	private String userId;
	
	private String unionId;
	private String scheduleName;
	private String occupationCode;
	private String otRuleName;
	
	
	public Long getOtRuleAssignmentId() {
		return otRuleAssignmentId;
	}
	public void setOtRuleAssignmentId(Long otRuleAssignmentId) {
		this.otRuleAssignmentId = otRuleAssignmentId;
	}
	public Long getContractId() {
		return contractId;
	}
	public void setContractId(Long contractId) {
		this.contractId = contractId;
	}
	public Long getContractUnionId() {
		return contractUnionId;
	}
	public void setContractUnionId(Long contractUnionId) {
		this.contractUnionId = contractUnionId;
	}
	public Date getEffectiveDate() {
		return effectiveDate;
	}
	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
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
	public void setContractUnionScheduleOccupationId(
			Long contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}
	/*public Long getHireLocationId() {
		return hireLocationId;
	}
	public void setHireLocationId(Long hireLocationId) {
		this.hireLocationId = hireLocationId;
	}*/
	public String getContractType() {
		return contractType;
	}
	public void setContractType(String contractType) {
		this.contractType = contractType;
	}
	public String getHolidayCode() {
		return holidayCode;
	}
	public void setHolidayCode(String holidayCode) {
		this.holidayCode = holidayCode;
	}
	public String getWorkZone() {
		return workZone;
	}
	public void setWorkZone(String workZone) {
		this.workZone = workZone;
	}
	public String getWorkState() {
		return workState;
	}
	public void setWorkState(String workState) {
		this.workState = workState;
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
	public Integer getNumberOfDaysWorked() {
		return numberOfDaysWorked;
	}
	public void setNumberOfDaysWorked(Integer numberOfDaysWorked) {
		this.numberOfDaysWorked = numberOfDaysWorked;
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
	public Long getOtRuleId() {
		return otRuleId;
	}
	public void setOtRuleId(Long otRuleId) {
		this.otRuleId = otRuleId;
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
	public String getOtRuleName() {
		return otRuleName;
	}
	public void setOtRuleName(String otRuleName) {
		this.otRuleName = otRuleName;
	}
	public String getUserId() {
		return userId;
	}
	public void setUserId(String userId) {
		this.userId = userId;
	}
	
}
