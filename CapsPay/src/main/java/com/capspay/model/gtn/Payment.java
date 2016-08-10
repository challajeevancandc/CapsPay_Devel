package com.capspay.model.gtn;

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
@Table(name = "Ps_Payment")
public class Payment implements Serializable {

	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Ps_Payment_Id")
	private Long paymentId;

	@Column(name = "Pay_Sheet_Id")
	private Long paySheetId;

	@Column(name = "Bank_Id")
	private Integer bankId;

	@Column(name = "Ps_Payment_Void_From_Id")
	private Long paymentVoidFromId;

	@Column(name = "Ps_Payment_Reissue_From_Id")
	private Long paymentReissueFromId;

	@Column(name = "Payment_Type")
	private String paymentType;

	@Column(name = "Is_Sep_Expense")
	private Integer isSepExpense;

	@Column(name = "Payment_Status")
	private String paymentStatus;

	@Column(name = "Payment_Number")
	private Integer paymentNumber;

	@Column(name = "Amount")
	private BigDecimal amount = BigDecimal.ZERO;

	@Column(name = "Check_Number")
	private String checkNumber;

	@Column(name = "Bank_Name")
	private String bankName;

	@Column(name = "Bank_Route")
	private String bankRoute;

	@Column(name = "Acct_Type")
	private String accountType;

	@Column(name = "Bank_Acct")
	private String bankAccount;

	@Column(name = "Limit_Amount")
	private BigDecimal limitAmount = BigDecimal.ZERO;

	@Column(name = "Memo_Line")
	private String memoLine;

	@Column(name = "Is_Deleted")
	private Integer isDeleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Created_On", updatable = false)
	private Date createdOn;

	@Column(name = "Cleared_Datetime")
	private Date clearedDateTime;

	@Column(name = "Updated_On")
	private Date updatedOn;

	@Column(name = "Updated_By")
	private Integer updatedBy;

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

	public Integer getIsSepExpense() {
		return isSepExpense;
	}

	public void setIsSepExpense(Integer isSepExpense) {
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

}
