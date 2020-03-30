package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class EorEmployeeDirectDepositDto implements Serializable {

	private static final long serialVersionUID = 4094682231267697770L;

	private Integer eorEmployeePaymentId;
	private Integer eorEmployeeId;
	private String bankName;
	private String bankRoute;
	private String accountType;
	private String bankAccount;
	private BigDecimal flatAmount;
	private String preNoteStatus;
	private String preNoteStatusDate;
	private Integer sequence;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Date createDatetime;
	private Integer updateUser;
	private Integer isPaperlessCheckStub;
	private String userId;
	private Integer isDirectDeposit = 0;
	private String message;
	private String splitBy;
	private BigDecimal percentAmount;
	private BigDecimal availBalance;
    
	public String getSplitBy() {
		return splitBy;
	}

	public void setSplitBy(String splitBy) {
		this.splitBy = splitBy;
	}

	public Integer getEorEmployeePaymentId() {
		return eorEmployeePaymentId;
	}

	public void setEorEmployeePaymentId(Integer eorEmployeePaymentId) {
		this.eorEmployeePaymentId = eorEmployeePaymentId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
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

	public BigDecimal getFlatAmount() {
		return flatAmount;
	}

	public void setFlatAmount(BigDecimal flatAmount) {
		this.flatAmount = flatAmount;
	}

	public BigDecimal getPercentAmount() {
		return percentAmount;
	}

	public void setPercentAmount(BigDecimal percentAmount) {
		this.percentAmount = percentAmount;
	}

	public BigDecimal getAvailBalance() {
		return availBalance;
	}

	public void setAvailBalance(BigDecimal availBalance) {
		this.availBalance = availBalance;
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

	public Integer getIsPaperlessCheckStub() {
		return isPaperlessCheckStub;
	}

	public void setIsPaperlessCheckStub(Integer isPaperlessCheckStub) {
		this.isPaperlessCheckStub = isPaperlessCheckStub;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getIsDirectDeposit() {
		return isDirectDeposit;
	}

	public void setIsDirectDeposit(Integer isDirectDeposit) {
		this.isDirectDeposit = isDirectDeposit;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

}
