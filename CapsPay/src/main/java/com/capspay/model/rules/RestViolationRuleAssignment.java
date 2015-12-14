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
	private Long restViolationRuleAssignmentId;

	@Column(name = "idContract")
	private Long contractId;

	@Column(name = "Union_Contract_Id")
	private Long contractUnionId;

	@Column(name = "Schedule_Id")
	private Long contractUnionScheduleId;

	@Column(name = "Schedule_Occupation_Id")
	private Long contractUnionScheduleOccupationId;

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
	private Long restViolationRuleId;

	@Column(name = "Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private int updateCount;

	@Column(name = "update_datetime")
	private Date updateDatetime;

	@Column(name = "update_user")
	private Long updateUser;

	/*
	 * @Column(name = "idUnion_jurisdiction")
	 * private Long hireLocationId;
	 */

	public Long getRestViolationRuleAssignmentId() {
		return restViolationRuleAssignmentId;
	}

	public void setRestViolationRuleAssignmentId(
			Long restViolationRuleAssignmentId) {
		this.restViolationRuleAssignmentId = restViolationRuleAssignmentId;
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

	public Long getRestViolationRuleId() {
		return restViolationRuleId;
	}

	public void setRestViolationRuleId(Long restViolationRuleId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
