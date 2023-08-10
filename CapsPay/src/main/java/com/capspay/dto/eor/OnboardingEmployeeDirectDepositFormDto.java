package com.capspay.dto.eor;

import java.util.List;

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
	private String userId;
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

	public List<OnboardingDirectDepositDetailsDto> getDirectDeposits() {
		return directDeposits;
	}

	public void setDirectDeposits(List<OnboardingDirectDepositDetailsDto> directDeposits) {
		this.directDeposits = directDeposits;
	}	
}
