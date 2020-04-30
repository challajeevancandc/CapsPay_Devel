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
 * 
 * @author svangara
 * 
 */

@Entity
@Table(name = "Hg_Spread_Of_Hours_Rule_Assignment")
public class SOHRuleAssignment implements Serializable {

	private static final long serialVersionUID = -3402158341002310066L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Spread_Of_Hours_Rule_Assignment_Id")
	private Integer sohRuleAssignmentId;

	@Column(name = "Spread_Of_Hours_Rule_Id")
	private Integer sohRuleId;
	
	@Column(name = "Contract_Id")
	private Integer contractId;

	@Column(name = "Effective_Date")
	private Date effectiveDate;

	@Column(name = "Union_Contract_Id")
	private Integer contractUnionId;

	@Column(name = "Schedule_Id")
	private Integer contractUnionScheduleId;

	@Column(name = "Schedule_Occupation_Id")
	private Integer contractUnionScheduleOccupationId;

	@Column(name = "Work_State")
	private String workState;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Created_On")
	private Date createDatetime;

	@Column(name = "Created_By")
	private Integer createUser;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getSohRuleAssignmentId() {
		return sohRuleAssignmentId;
	}

	public void setSohRuleAssignmentId(Integer sohRuleAssignmentId) {
		this.sohRuleAssignmentId = sohRuleAssignmentId;
	}

	public Integer getSohRuleId() {
		return sohRuleId;
	}

	public void setSohRuleId(Integer sohRuleId) {
		this.sohRuleId = sohRuleId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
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

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Integer getCreateUser() {
		return createUser;
	}

	public void setCreateUser(Integer createUser) {
		this.createUser = createUser;
	}
}