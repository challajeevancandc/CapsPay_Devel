package com.capspay.model.rules;

import java.io.Serializable;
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
@Table(name = "hg_consec_day_rule_assignment")
public class ConsecDayRuleAssignment implements Serializable {

	
	private static final long serialVersionUID = 6718001154893605989L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idhg_consec_day_rule_assignment")
	private Long consecutiveDayRuleAssignmentId;
	
	@Column(name = "idContract")
	private Long contractId;
	
	@Column(name = "unworked_day_type")
	private String dayType;
	
	@Column(name = "work_status_desc")
	private String workStatusDescription;
	
	@Column(name = "day_number")
	private String dayNumber;
	
	@Column(name = "day_of_week")
	private String dayOfWeek;
	
	@Column(name = "idUnionContract")
	private Long contractUnionId;
	
	@Column(name = "idSchedule")
	private Long contractUnionScheduleId;
	
	@Column(name = "idScheduleOccupation")
	private Long contractUnionScheduleOccupationId;
	
	@Column(name = "contract_type")
	private String contractType;
	
	@Column(name = "work_zone")
	private String workZone;
	
	@Column(name = "prod")
	private String prod;
	
	@Column(name = "budget")
	private String budget;
	
	@Column(name = "project_category")
	private String projectCategory;
	
	@Column(name = "project_special_rule")
	private String projectSpecialRule;
	
	@Column(name = "idhg_consec_day_rule")
	private Long consecutiveDayRuleId;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date(); 
	
	@Column(name = "update_count")
	private Integer updateCount = 0;
	
	@Column(name = "update_user")
	private Long updateUser;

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

}
