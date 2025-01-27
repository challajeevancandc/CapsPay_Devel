package com.capspay.dto.eor;

import java.math.BigDecimal;
import java.util.Date;

import com.capspay.utils.ApplicationConstants;
import com.fasterxml.jackson.annotation.JsonIgnore;
import com.google.gson.annotations.Expose;

public class OnboardingDirectDepositDetailsDto {
	
	private String childPackageTrackingId;
	private String documentPageNumbers;
	@JsonIgnore
	private Integer eorEmployeePaymentId;
	@JsonIgnore
	private Integer eorEmployeeId;
	private String bankName;
	private String bankRoute;
	private String accountType;
	private String bankAccount;
	private BigDecimal limitAmount;
	private Integer sequence;
	private Integer isPaperlessCheckStub;
	private String splitBy;
	private Integer percentAmount;
	@JsonIgnore
	private int isFMSRequest = 0;
	@JsonIgnore
	private Long lastPayrollInputId;
	private Integer isDDTermination;
	private String comments;
	private String employeeSignature;
	private Integer eorEmployeeMasterId;
	
	
	public String getChildPackageTrackingId() {
		return childPackageTrackingId;
	}
	public void setChildPackageTrackingId(String childPackageTrackingId) {
		this.childPackageTrackingId = childPackageTrackingId;
	}
	public String getDocumentPageNumbers() {
		return documentPageNumbers;
	}
	public void setDocumentPageNumbers(String documentPageNumbers) {
		this.documentPageNumbers = documentPageNumbers;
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
	public BigDecimal getLimitAmount() {
		return limitAmount;
	}
	public void setLimitAmount(BigDecimal limitAmount) {
		this.limitAmount = limitAmount;
	}
	public Integer getSequence() {
		return sequence;
	}
	public void setSequence(Integer sequence) {
		this.sequence = sequence;
	}
	public Integer getIsPaperlessCheckStub() {
		return isPaperlessCheckStub;
	}
	public void setIsPaperlessCheckStub(Integer isPaperlessCheckStub) {
		this.isPaperlessCheckStub = isPaperlessCheckStub;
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
	public int getIsFMSRequest() {
		return isFMSRequest;
	}
	public void setIsFMSRequest(int isFMSRequest) {
		this.isFMSRequest = isFMSRequest;
	}
	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}
	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}

	public Integer getIsDDTermination() {
		return isDDTermination;
	}
	public void setIsDDTermination(Integer isDDTermination) {
		this.isDDTermination = isDDTermination;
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

	public Integer getEorEmployeeMasterId() {
		return eorEmployeeMasterId;
	}
	public void setEorEmployeeMasterId(Integer eorEmployeeMasterId) {
		this.eorEmployeeMasterId = eorEmployeeMasterId;
	}
}
