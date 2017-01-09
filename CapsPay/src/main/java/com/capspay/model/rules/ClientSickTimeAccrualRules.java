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
 * model for rules - ClientSickTimeAccrualRules
 * 
 * @author svangara
 * 
 */

@Entity
@Table(name = "Client_Sick_Time_Accrual_Rule")
public class ClientSickTimeAccrualRules implements Serializable {
	
	private static final long serialVersionUID = -8180621408593458246L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Sick_Time_Accrual_Rule_Id")
	private Integer clientSickTimeAccrualRuleId;
	
	@Column(name = "Sick_Time_Rule_Id")
	private Integer sickTimeAccrualRuleId;
	
	@Column(name = "Client_Id")
	private Integer clientId;
	
	@Column(name = "Max_Accrual_Per_Year")
	private Integer maximumAccrualPerYear;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getClientSickTimeAccrualRuleId() {
		return clientSickTimeAccrualRuleId;
	}

	public void setClientSickTimeAccrualRuleId(Integer clientSickTimeAccrualRuleId) {
		this.clientSickTimeAccrualRuleId = clientSickTimeAccrualRuleId;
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

	public Integer getMaximumAccrualPerYear() {
		return maximumAccrualPerYear;
	}

	public void setMaximumAccrualPerYear(Integer maximumAccrualPerYear) {
		this.maximumAccrualPerYear = maximumAccrualPerYear;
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

}
