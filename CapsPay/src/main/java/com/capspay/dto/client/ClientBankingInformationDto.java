package com.capspay.dto.client;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ClientBankingInformationDto implements Serializable {

	private static final long serialVersionUID = -1237753560562931276L;

	private Integer clientBankingInformationId;
	private Integer clientId;
	private Integer isActive;
	private String bankName;
	private String bankRoute;
	private String accountType;
	private String bankAccount;
	private BigDecimal limitAmount;
	private String preNoteStatus;
	private String preNoteStatusDate;
	private Integer sequence;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Date createDatetime;
	private Integer updateUser;
	private String comments;
	private String userId;
	
	private Integer isACHDebitConsolidateToOneTransaction;
	private Integer isACHDebitSpecialRequirements;
	private Integer isClientBankingACHDebit;

	public Integer getClientBankingInformationId() {
		return clientBankingInformationId;
	}

	public void setClientBankingInformationId(Integer clientBankingInformationId) {
		this.clientBankingInformationId = clientBankingInformationId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}

	public String getBankName() {
		return bankName;
	}

	public void setBankName(String bankName) {
		this.bankName = bankName;
	}

	public String getBankRoute() {
		return bankRoute;
	}

	public void setBankRoute(String bankRoute) {
		this.bankRoute = bankRoute;
	}

	public String getAccountType() {
		return accountType;
	}

	public void setAccountType(String accountType) {
		this.accountType = accountType;
	}

	public String getBankAccount() {
		return bankAccount;
	}

	public void setBankAccount(String bankAccount) {
		this.bankAccount = bankAccount;
	}

	public BigDecimal getLimitAmount() {
		return limitAmount;
	}

	public void setLimitAmount(BigDecimal limitAmount) {
		this.limitAmount = limitAmount;
	}

	public String getPreNoteStatus() {
		return preNoteStatus;
	}

	public void setPreNoteStatus(String preNoteStatus) {
		this.preNoteStatus = preNoteStatus;
	}

	public String getPreNoteStatusDate() {
		return preNoteStatusDate;
	}

	public void setPreNoteStatusDate(String preNoteStatusDate) {
		this.preNoteStatusDate = preNoteStatusDate;
	}

	public Integer getSequence() {
		return sequence;
	}

	public void setSequence(Integer sequence) {
		this.sequence = sequence;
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getComments() {
		return comments;
	}

	public void setComments(String comments) {
		this.comments = comments;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getIsACHDebitConsolidateToOneTransaction() {
		return isACHDebitConsolidateToOneTransaction;
	}

	public void setIsACHDebitConsolidateToOneTransaction(Integer isACHDebitConsolidateToOneTransaction) {
		this.isACHDebitConsolidateToOneTransaction = isACHDebitConsolidateToOneTransaction;
	}

	public Integer getIsACHDebitSpecialRequirements() {
		return isACHDebitSpecialRequirements;
	}

	public void setIsACHDebitSpecialRequirements(Integer isACHDebitSpecialRequirements) {
		this.isACHDebitSpecialRequirements = isACHDebitSpecialRequirements;
	}

	public Integer getIsClientBankingACHDebit() {
		return isClientBankingACHDebit;
	}

	public void setIsClientBankingACHDebit(Integer isClientBankingACHDebit) {
		this.isClientBankingACHDebit = isClientBankingACHDebit;
	}

}
