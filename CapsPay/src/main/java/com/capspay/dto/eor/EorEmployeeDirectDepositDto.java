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
	private BigDecimal limitAmount;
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
	private Integer percentAmount;
	private String ssn;
	private int isFMSRequest = 0;
	private String lastName;
	private Integer employeeTypeId;
	private Long lastPayrollInputId;
	
	// Extra fields for IPCP DD Automation
	private Integer isDDSkipped;
	private Integer isDDReviewRequired;
	private String firstName;
	private String middleName;
	private String productionCompany;
	private String effectiveDate;
	private String terminationDate;
	private String comments;
	private String employeeSignature;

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

	public String getSplitBy() {
		return splitBy;
	}

	public void setSplitBy(String splitBy) {
		this.splitBy = splitBy;
	}

	public Integer getPercentAmount() {
		return percentAmount;
	}

	public void setPercentAmount(Integer percentAmount) {
		this.percentAmount = percentAmount;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public int getIsFMSRequest() {
		return isFMSRequest;
	}

	public void setIsFMSRequest(int isFMSRequest) {
		this.isFMSRequest = isFMSRequest;
	}

	public String getLastName() {
		return lastName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}

	public void setEmployeeTypeId(Integer employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}

	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}

	public Integer getIsDDSkipped() {
		return isDDSkipped;
	}

	public void setIsDDSkipped(Integer isDDSkipped) {
		this.isDDSkipped = isDDSkipped;
	}

	public Integer getIsDDReviewRequired() {
		return isDDReviewRequired;
	}

	public void setIsDDReviewRequired(Integer isDDReviewRequired) {
		this.isDDReviewRequired = isDDReviewRequired;
	}

	public String getFirstName() {
		return firstName;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public String getMiddleName() {
		return middleName;
	}

	public void setMiddleName(String middleName) {
		this.middleName = middleName;
	}

	public String getProductionCompany() {
		return productionCompany;
	}

	public void setProductionCompany(String productionCompany) {
		this.productionCompany = productionCompany;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public String getTerminationDate() {
		return terminationDate;
	}

	public void setTerminationDate(String terminationDate) {
		this.terminationDate = terminationDate;
	}

	public String getComments() {
		return comments;
	}

	public void setComments(String comments) {
		this.comments = comments;
	}

	public String getEmployeeSignature() {
		return employeeSignature;
	}

	public void setEmployeeSignature(String employeeSignature) {
		this.employeeSignature = employeeSignature;
	}
}