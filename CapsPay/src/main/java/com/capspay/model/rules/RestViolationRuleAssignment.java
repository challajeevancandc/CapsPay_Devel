package com.capspay.model.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

/**
 * @author apuppala
 * 
 */
@Entity
@Table(name = "Hg_Rest_Violation_Rule_Assignment")
public class RestViolationRuleAssignment implements Serializable {

	private static final long serialVersionUID = 6017851188704736129L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Hg_Rest_Violation_Rule_Assignment_Id")
	private Integer restViolationRuleAssignmentId;

	@Column(name = "Contract_Id")
	private Integer contractId;

	@Column(name = "Union_Contract_Id")
	private Integer contractUnionId;

	@Column(name = "Schedule_Id")
	private Integer contractUnionScheduleId;

	@Column(name = "Schedule_Occupation_Id")
	private Integer contractUnionScheduleOccupationId;

	@Column(name = "Contract_Type")
	private String contractType;

	@Column(name = "Work_Zone")
	private String workZone;

	@Column(name = "Is_Prod")
	private String prod;

	@Column(name = "Budget")
	private String budget;

	@Column(name = "Prior_Day_Elapsed_Hrs")
	private BigDecimal priorDayElapsedHours;

	@Column(name = "Project_Category")
	private String projectCategory;

/*	@Column(name = "Project_Special_Rule")
	private String projectSpecialRule;

	@Column(name = "Day_Number")
	private String dayNumber;

	@Column(name = "Day_Of_Week")
	private String dayOfWeek;*/

	@Column(name = "Hg_Rest_Violation_Rule_Id")
	private Integer restViolationRuleId;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private int updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	/*
	 * @Column(name = "idUnion_jurisdiction")
	 * private Integer hireLocationId;
	 */

	public Integer getRestViolationRuleAssignmentId() {
		return restViolationRuleAssignmentId;
	}

	public void setRestViolationRuleAssignmentId(
			Integer restViolationRuleAssignmentId) {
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

	public void setContractUnionScheduleOccupationId(
			Integer contractUnionScheduleOccupationId) {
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

/*	public String getProjectSpecialRule() {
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
	}*/

	public Integer getRestViolationRuleId() {
		return restViolationRuleId;
	}

	public void setRestViolationRuleId(Integer restViolationRuleId) {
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

}
