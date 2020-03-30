package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class GtnEmployeePaymentDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long eorEmployeePaymentId;

	private Long paymentId;

	private Long paySheetId;

	private Integer bankId;

	private Long paymentVoidFromId;

	private Long paymentReissueFromId;

	private String paymentType;

	private int isSepExpense;

	private String paymentStatus;

	private Integer paymentNumber;

	private BigDecimal amount = BigDecimal.ZERO;

	private String checkNumber;

	private String bankName;

	private String bankRoute;

	private String accountType;

	private String bankAccount;

	private BigDecimal limitAmount = BigDecimal.ZERO;
	
	private BigDecimal percentAmount = BigDecimal.ZERO;
	
	private BigDecimal availBalance = BigDecimal.ZERO;

	private String memoLine;

	private Integer isDeleted;

	private Integer updateCount;

	private Date createdOn;

	private Date clearedDateTime;

	private Date updatedOn;

	private Integer updatedBy;

	private int sequence;
	
	private BigDecimal netAmount = BigDecimal.ZERO;
	
	private int isFinalize = 0;

	public Long getEorEmployeePaymentId() {
		return eorEmployeePaymentId;
	}

	public void setEorEmployeePaymentId(Long eorEmployeePaymentId) {
		this.eorEmployeePaymentId = eorEmployeePaymentId;
	}

	public Long getPaymentId() {
		return paymentId;
	}

	public void setPaymentId(Long paymentId) {
		this.paymentId = paymentId;
	}

	public Long getPaySheetId() {
		return paySheetId;
	}

	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}

	public Integer getBankId() {
		return bankId;
	}

	public void setBankId(Integer bankId) {
		this.bankId = bankId;
	}

	public Long getPaymentVoidFromId() {
		return paymentVoidFromId;
	}

	public void setPaymentVoidFromId(Long paymentVoidFromId) {
		this.paymentVoidFromId = paymentVoidFromId;
	}

	public Long getPaymentReissueFromId() {
		return paymentReissueFromId;
	}

	public void setPaymentReissueFromId(Long paymentReissueFromId) {
		this.paymentReissueFromId = paymentReissueFromId;
	}

	public String getPaymentType() {
		return paymentType;
	}

	public void setPaymentType(String paymentType) {
		this.paymentType = paymentType;
	}

	public int getIsSepExpense() {
		return isSepExpense;
	}

	public void setIsSepExpense(int isSepExpense) {
		this.isSepExpense = isSepExpense;
	}

	public String getPaymentStatus() {
		return paymentStatus;
	}

	public void setPaymentStatus(String paymentStatus) {
		this.paymentStatus = paymentStatus;
	}

	public Integer getPaymentNumber() {
		return paymentNumber;
	}

	public void setPaymentNumber(Integer paymentNumber) {
		this.paymentNumber = paymentNumber;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

	public String getCheckNumber() {
		return checkNumber;
	}

	public void setCheckNumber(String checkNumber) {
		this.checkNumber = checkNumber;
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

	public String getMemoLine() {
		return memoLine;
	}

	public void setMemoLine(String memoLine) {
		this.memoLine = memoLine;
	}

	public Integer getIsDeleted() {
		return isDeleted;
	}

	public void setIsDeleted(Integer isDeleted) {
		this.isDeleted = isDeleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getCreatedOn() {
		return createdOn;
	}

	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}

	public Date getClearedDateTime() {
		return clearedDateTime;
	}

	public void setClearedDateTime(Date clearedDateTime) {
		this.clearedDateTime = clearedDateTime;
	}

	public Date getUpdatedOn() {
		return updatedOn;
	}

	public void setUpdatedOn(Date updatedOn) {
		this.updatedOn = updatedOn;
	}

	public Integer getUpdatedBy() {
		return updatedBy;
	}

	public void setUpdatedBy(Integer updatedBy) {
		this.updatedBy = updatedBy;
	}

	public int getSequence() {
		return sequence;
	}

	public void setSequence(int sequence) {
		this.sequence = sequence;
	}

	public BigDecimal getNetAmount() {
		return netAmount;
	}

	public void setNetAmount(BigDecimal netAmount) {
		this.netAmount = netAmount;
	}

	public int getIsFinalize() {
		return isFinalize;
	}

	public void setIsFinalize(int isFinalize) {
		this.isFinalize = isFinalize;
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
	

}
