package com.capspay.dto.client;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ClientRebatesDto implements Serializable {

	private static final long serialVersionUID = -3524176258971881209L;

	private Integer clientRebatesId;
	private Integer clientId;
	private BigDecimal rate;
	private String effectiveDate;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private String rebateType;
	private String glDebitAccount;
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

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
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
