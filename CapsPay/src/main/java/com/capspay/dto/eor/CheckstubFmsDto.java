package com.capspay.dto.eor;

public class CheckstubFmsDto {
	
	private Long checkNumber;
	
	private Integer eorId;
	
	private String ssn;
	
	private String payDate;
	
	private Long clientId;
	
	private Long projectId;
	
	private Integer updatedBy;
	
	private String firstName;
	
	private String lastName;
	private String workStartDate;
	private String workEndDate;
	private Integer taxYear;
	private float checkAmount;
	private Boolean isVoided;
	private Integer employeeId;
	
	private Long paySheetId;
	private Boolean isOverride;
	private String fileRefId;
	
	public Long getCheckNumber() {
		return checkNumber;
	}
	public void setCheckNumber(Long checkNumber) {
		this.checkNumber = checkNumber;
	}
	public Integer getEorId() {
		return eorId;
	}
	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}
	public String getSsn() {
		return ssn;
	}
	public void setSsn(String ssn) {
		this.ssn = ssn;
	}
	public String getPayDate() {
		return payDate;
	}
	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}
	public Long getClientId() {
		return clientId;
	}
	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}
	public Long getProjectId() {
		return projectId;
	}
	public void setProjectId(Long projectId) {
		this.projectId = projectId;
	}
	public Integer getUpdatedBy() {
		return updatedBy;
	}
	public void setUpdatedBy(Integer updatedBy) {
		this.updatedBy = updatedBy;
	}
	public String getFirstName() {
		return firstName;
	}
	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}
	public String getLastName() {
		return lastName;
	}
	public void setLastName(String lastName) {
		this.lastName = lastName;
	}
	
	public String getWorkStartDate() {
		return workStartDate;
	}
	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}
	public String getWorkEndDate() {
		return workEndDate;
	}
	public void setWorkEndDate(String workEndDate) {
		this.workEndDate = workEndDate;
	}
	public Integer getTaxYear() {
		return taxYear;
	}
	public void setTaxYear(Integer taxYear) {
		this.taxYear = taxYear;
	}
	public float getCheckAmount() {
		return checkAmount;
	}
	public void setCheckAmount(float checkAmount) {
		this.checkAmount = checkAmount;
	}
	public Boolean getIsVoided() {
		return isVoided;
	}
	public void setIsVoided(Boolean isVoided) {
		this.isVoided = isVoided;
	}
	public Integer getEmployeeId() {
		return employeeId;
	}
	public void setEmployeeId(Integer employeeId) {
		this.employeeId = employeeId;
	}
	public Long getPaySheetId() {
		return paySheetId;
	}
	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}
	public Boolean getIsOverride() {
		return isOverride;
	}
	public void setIsOverride(Boolean isOverride) {
		this.isOverride = isOverride;
	}
	public String getFileRefId() {
		return fileRefId;
	}
	public void setFileRefId(String fileRefId) {
		this.fileRefId = fileRefId;
	}
	
}
