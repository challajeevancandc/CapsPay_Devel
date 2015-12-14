package com.capspay.model.rules;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Hg_Night_Premium_Assignment")
public class NightPremiumAssignment implements Serializable {

	private static final long serialVersionUID = -5007975074923894402L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Night_Premium_Assignment_Id")
	private Long nightPremiumAssignmentId;

	@Column(name = "idContract")
	private Long contractId;

	@Column(name = "Effective_Date")
	private Date effectiveDate;

	@Column(name = "Union_Contract_Id")
	private Long contractUnionId;

	@Column(name = "Schedule_Id")
	private Long contractUnionScheduleId;

	@Column(name = "Schedule_Occupation_Id")
	private Long contractUnionScheduleOccupationId;

	@Column(name = "Night_Premium_Id")
	private Long nightPremiumId;

	@Column(name = "Contract_Type")
	private String contractType;

	@Column(name = "Work_Zone")
	private String workZone;

	@Column(name = "Work_State")
	private String workState;

	@Column(name = "Is_Prod")
	private String prod;

	@Column(name = "Budget")
	private String budget;

	@Column(name = "Project_Category")
	private String projectCategory;

	@Column(name = "Project_Special_Rule")
	private String projectSpecialRule;

	@Column(name = "Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "update_datetime")
	private Date updateDatetime;

	@Column(name = "update_user")
	private Long updateUser;

	public Long getNightPremiumAssignmentId() {
		return nightPremiumAssignmentId;
	}

	public void setNightPremiumAssignmentId(Long nightPremiumAssignmentId) {
		this.nightPremiumAssignmentId = nightPremiumAssignmentId;
	}

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
		this.contractId = contractId;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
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

	public Long getNightPremiumId() {
		return nightPremiumId;
	}

	public void setNightPremiumId(Long nightPremiumId) {
		this.nightPremiumId = nightPremiumId;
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

}
