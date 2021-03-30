package com.capspay.model.client;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Cl_Client_Rebates")
public class ClientRebates implements Serializable {

	private static final long serialVersionUID = 3106235928608849935L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Rebates_Id")
	private Integer clientRebatesId;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Rate")
	private BigDecimal rate;

	@Column(name = "Effective_Date")
	private String effectiveDate;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	

	@Column(name = "Rebate_Type")
	private String rebateType;
	
	@Column(name = "Gl_Acct_Debit")
	private String glDebitAccount;
	
	@Column(name = "Gl_Acct_Credit")
	private String glCreditAccount;

	public Integer getClientRebatesId() {
		return clientRebatesId;
	}

	public void setClientRebatesId(Integer clientRebatesId) {
		this.clientRebatesId = clientRebatesId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public BigDecimal getRate() {
		return rate;
	}

	public void setRate(BigDecimal rate) {
		this.rate = rate;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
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

	public String getRebateType() {
		return rebateType;
	}

	public void setRebateType(String rebateType) {
		this.rebateType = rebateType;
	}

	public String getGlDebitAccount() {
		return glDebitAccount;
	}

	public void setGlDebitAccount(String glDebitAccount) {
		this.glDebitAccount = glDebitAccount;
	}

	public String getGlCreditAccount() {
		return glCreditAccount;
	}

	public void setGlCreditAccount(String glCreditAccount) {
		this.glCreditAccount = glCreditAccount;
	}
	
}
