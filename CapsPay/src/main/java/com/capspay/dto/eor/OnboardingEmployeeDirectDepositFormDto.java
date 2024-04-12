package com.capspay.dto.eor;

import java.util.List;

import com.fasterxml.jackson.annotation.JsonIgnore;

public class OnboardingEmployeeDirectDepositFormDto {
	
	private Integer isDirectDepositActive;
	private Long batchId;
	private String ssn;
	private String firstName;
	private String middleName;
	private String lastName;
	private Integer employeeTypeId;
	private String productionCompany;
	private Integer isDDSkipped;
	private Integer isDDReviewRequired;
	private Integer updateUser;
	@JsonIgnore
	private String userId;
	private String source;
	@JsonIgnore
	private Long payrollInputId;
	@JsonIgnore
	private String fileReferenceId;
	private String fedId;
	private String corpName;
	private List<OnboardingDirectDepositDetailsDto> directDeposits;	
	
	public Integer getIsDirectDepositActive() {
		return isDirectDepositActive;
	}
	
	public void setIsDirectDepositActive(Integer isDirectDepositActive) {
		this.isDirectDepositActive = isDirectDepositActive;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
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

	public String getProductionCompany() {
		return productionCompany;
	}

	public void setProductionCompany(String productionCompany) {
		this.productionCompany = productionCompany;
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
	
	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
	}

	public Long getPayrollInputId() {
		return payrollInputId;
	}

	public void setPayrollInputId(Long payrollInputId) {
		this.payrollInputId = payrollInputId;
	}

	public String getFileReferenceId() {
		return fileReferenceId;
	}

	public void setFileReferenceId(String fileReferenceId) {
		this.fileReferenceId = fileReferenceId;
	}

	public String getFedId() {
		return fedId;
	}
	public void setFedId(String fedId) {
		this.fedId = fedId;
	}
	public String getCorpName() {
		return corpName;
	}
	public void setCorpName(String corpName) {
		this.corpName = corpName;
	}
	public List<OnboardingDirectDepositDetailsDto> getDirectDeposits() {
		return directDeposits;
	}

	public void setDirectDeposits(List<OnboardingDirectDepositDetailsDto> directDeposits) {
		this.directDeposits = directDeposits;
	}	
}
