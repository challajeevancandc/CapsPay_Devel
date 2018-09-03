package com.capspay.model.client;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;


/**
 * model for client - Client Employee Sick Time Accrual
 * 
 * @author svangara
 * 
 */

@Entity
@Table(name = "Client_Employee_Sick_Time_Accrual")
public class ClientEmployeeSickTimeAccrual implements Serializable {

	private static final long serialVersionUID = -8756537657597044065L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Employee_Sick_Time_Accrual_Id")
	private Integer clientEmployeeSickTimeAccrualId;

	@Column(name = "Sick_Time_Rule_Id")
	private Integer sickTimeAccrualRuleId;
	
	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Eor_Employee_Id")
	private Integer eorEmployeeId;

	@Column(name = "Max_Accrual_Per_Year")
	private Integer maximumAccrualPerYear;

	@Column(name = "Is_Apply_Sick_Time")
	private Integer isApplySickTime;
	
	@Column(name = "Available_Balance_Cap")
	private Integer availableBalanceCap;
	
	@Column(name = "Front_Load_Hours")
	private Integer frontLoadHours;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Is_Force_Eligibility")
	private Integer isForceEligibility;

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

	public Integer getIsForceEligibility() {
		return isForceEligibility;
	}

	public void setIsForceEligibility(Integer isForceEligibility) {
		this.isForceEligibility = isForceEligibility;
	}

}
