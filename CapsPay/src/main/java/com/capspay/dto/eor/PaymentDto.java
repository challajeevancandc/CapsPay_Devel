package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class PaymentDto implements Serializable {

	private static final long serialVersionUID = 4381014929393358536L;

	private Long paymentId;
	private Long paySheetId;
	private Long payCardVoidId;
	private Long bankId;
	private String paymentType;
	private Integer isSepExpense;
	private String paymentStatus;
	private Integer paymentNumber;
	private BigDecimal amount;
	private String checkPrefix;
	private Integer checkNumber;
	private String bankName;
	private String bankRoute;
	private String accountType;
	private String bankAccountt;
	private BigDecimal limitAmount = BigDecimal.ZERO;
	private String memoLine;
	// Object state
	private Integer deleted;
	private Date createDatetime;
	private String userId;
	private Date updateDatetime;
	private Integer updateCount;
	private Integer updateUser;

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

	public Long getPayCardVoidId() {
		return payCardVoidId;
	}

	public void setPayCardVoidId(Long payCardVoidId) {
		this.payCardVoidId = payCardVoidId;
	}

	public Long getBankId() {
		return bankId;
	}

	public void setBankId(Long bankId) {
		this.bankId = bankId;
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

	public String getCheckPrefix() {
		return checkPrefix;
	}

	public void setCheckPrefix(String checkPrefix) {
		this.checkPrefix = checkPrefix;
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
		return accountType;
	}

	public void setAccountType(String accountType) {
		this.accountType = accountType;
	}

	public String getBankAccountt() {
		return bankAccountt;
	}

	public void setBankAccountt(String bankAccountt) {
		this.bankAccountt = bankAccountt;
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

}
