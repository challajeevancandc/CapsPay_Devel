package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

/**
 * @author apuppala
 *
 */
public class RestViolationRuleAssignmentDto implements Serializable {

	private static final long serialVersionUID = -5646786874504792810L;

	private Integer restViolationRuleAssignmentId;
	private Integer contractId;
	private Integer contractUnionId;
	private Integer contractUnionScheduleId;
	private Integer contractUnionScheduleOccupationId;
	private String contractType;
	private String workZone;
	private String prod;
	private String budget;
	private BigDecimal priorDayElapsedHours;
	private String projectCategory;
	private String projectSpecialRule;
	private String dayNumber;
	private String dayOfWeek;
	private Integer restViolationRuleId;
	private Integer deleted;
	private int updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private Integer projectCategoryId;
	private Integer contractTypeId;
	private Integer budgetTypeId;

	private String unionId;
	private String scheduleName;
	private String occupationCode;
	private String ruleName;
	private String restViolationRuleDescription;

	public Integer getRestViolationRuleAssignmentId() {
		return restViolationRuleAssignmentId;
	}

	public void setRestViolationRuleAssignmentId(Integer restViolationRuleAssignmentId) {
		this.restViolationRuleAssignmentId = restViolationRuleAssignmentId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Integer getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Integer contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(Integer contractUnionScheduleOccupationId) {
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

	public BigDecimal getPriorDayElapsedHours() {
		return priorDayElapsedHours;
	}

	public void setPriorDayElapsedHours(BigDecimal priorDayElapsedHours) {
		this.priorDayElapsedHours = priorDayElapsedHours;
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

	public Integer getRestViolationRuleId() {
		return restViolationRuleId;
	}

	public void setRestViolationruleId(Integer restViolationRuleId) {
		this.restViolationRuleId = restViolationRuleId;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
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

	public String getRuleName() {
		return ruleName;
	}

	public void setRuleName(String ruleName) {
		this.ruleName = ruleName;
	}

	public void setRestViolationRuleId(Integer restViolationRuleId) {
		this.restViolationRuleId = restViolationRuleId;
	}

	public String getRestViolationRuleDescription() {
		return restViolationRuleDescription;
	}

	public void setRestViolationRuleDescription(String restViolationRuleDescription) {
		this.restViolationRuleDescription = restViolationRuleDescription;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getProjectCategoryId() {
		return projectCategoryId;
	}

	public void setProjectCategoryId(Integer projectCategoryId) {
		this.projectCategoryId = projectCategoryId;
	}

	public Integer getContractTypeId() {
		return contractTypeId;
	}

	public void setContractTypeId(Integer contractTypeId) {
		this.contractTypeId = contractTypeId;
	}

	public Integer getBudgetTypeId() {
		return budgetTypeId;
	}

	public void setBudgetTypeId(Integer budgetTypeId) {
		this.budgetTypeId = budgetTypeId;
	}
}
