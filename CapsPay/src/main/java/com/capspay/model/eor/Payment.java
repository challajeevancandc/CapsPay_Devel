package com.capspay.model.eor;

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

	private static final long serialVersionUID = 4818147536650825971L;
	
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
	private String  paymentType;

	@Column(name = "Is_Sep_Expense")
	private Integer isSeperateExpense;

	@Column(name = "Payment_Status")
	private String paymentStatus;

	@Column(name = "Payment_Number")
	private Integer paymentNumber;

	@Column(name = "Amount")
	private BigDecimal amount;

	@Column(name = "Check_Number")
	private Integer checkNumber;

	@Column(name = "Bank_Name")
	private String bankName;

	@Column(name = "Bank_Route")
	private String bankRoute;

	@Column(name = "Acct_Type")
	private String AccountType;
	
	@Column(name = "Bank_Acct")
	private String BankAccount;
	
	@Column(name = "Limit_Amount")
	private BigDecimal limitAmount;
	
	@Column(name = "Memo_Line")
	private String memoLine;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;

	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Cleared_Datetime")
	private Date clearedDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Timecard_Header_Void_Id")
	private Integer timecardHeaderVoidId;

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

	public Integer getIsSeperateExpense() {
		return isSeperateExpense;
	}

	public void setIsSeperateExpense(Integer isSeperateExpense) {
		this.isSeperateExpense = isSeperateExpense;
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

	public Integer getCheckNumber() {
		return checkNumber;
	}

	public void setCheckNumber(Integer checkNumber) {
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
		return AccountType;
	}

	public void setAccountType(String accountType) {
		AccountType = accountType;
	}

	public String getBankAccount() {
		return BankAccount;
	}

	public void setBankAccount(String bankAccount) {
		BankAccount = bankAccount;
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Date getClearedDatetime() {
		return clearedDatetime;
	}

	public void setClearedDatetime(Date clearedDatetime) {
		this.clearedDatetime = clearedDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getTimecardHeaderVoidId() {
		return timecardHeaderVoidId;
	}

	public void setTimecardHeaderVoidId(Integer timecardHeaderVoidId) {
		this.timecardHeaderVoidId = timecardHeaderVoidId;
	}

}
