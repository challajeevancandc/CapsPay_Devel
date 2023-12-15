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
	
	private String employeeName;
	private String checkName;
	private String checkStatus;
	private String clearDate;
	private String checkGross;
	private String weekEndingDate;
	private String prodcoName;
	private String projectTitle;
	private Boolean isSentToGL;
	private Integer projectOrgId;
	private Integer clientOrgId;
	private String clientName;   	
	private Integer parentClientId;	
	private String parentClientName;
	private Integer parentClientOrgId;
	private Long batchId;
	
	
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
	
	public String getEmployeeName() {
		return employeeName;
	}
	public void setEmployeeName(String employeeName) {
		this.employeeName = employeeName;
	}
	public String getCheckName() {
		return checkName;
	}
	public void setCheckName(String checkName) {
		this.checkName = checkName;
	}
	public String getCheckStatus() {
		return checkStatus;
	}
	public void setCheckStatus(String checkStatus) {
		this.checkStatus = checkStatus;
	}
	public String getClearDate() {
		return clearDate;
	}
	public void setClearDate(String clearDate) {
		this.clearDate = clearDate;
	}
	public String getCheckGross() {
		return checkGross;
	}
	public void setCheckGross(String checkGross) {
		this.checkGross = checkGross;
	}
	public String getWeekEndingDate() {
		return weekEndingDate;
	}
	public void setWeekEndingDate(String weekEndingDate) {
		this.weekEndingDate = weekEndingDate;
	}
	public String getProdcoName() {
		return prodcoName;
	}
	public void setProdcoName(String prodcoName) {
		this.prodcoName = prodcoName;
	}
	public String getProjectTitle() {
		return projectTitle;
	}
	public void setProjectTitle(String projectTitle) {
		this.projectTitle = projectTitle;
	}
	public Boolean getIsSentToGL() {
		return isSentToGL;
	}
	public void setIsSentToGL(Boolean isSentToGL) {
		this.isSentToGL = isSentToGL;
	}
	public Integer getProjectOrgId() {
		return projectOrgId;
	}
	public void setProjectOrgId(Integer projectOrgId) {
		this.projectOrgId = projectOrgId;
	}
	public Integer getClientOrgId() {
		return clientOrgId;
	}
	public void setClientOrgId(Integer clientOrgId) {
		this.clientOrgId = clientOrgId;
	}
	public String getClientName() {
		return clientName;
	}
	public void setClientName(String clientName) {
		this.clientName = clientName;
	}
	public Integer getParentClientId() {
		return parentClientId;
	}
	public void setParentClientId(Integer parentClientId) {
		this.parentClientId = parentClientId;
	}
	public String getParentClientName() {
		return parentClientName;
	}
	public void setParentClientName(String parentClientName) {
		this.parentClientName = parentClientName;
	}
	public Integer getParentClientOrgId() {
		return parentClientOrgId;
	}
	public void setParentClientOrgId(Integer parentClientOrgId) {
		this.parentClientOrgId = parentClientOrgId;
	}
	
	
	public Long getBatchId() {
		return batchId;
	}
	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}	
}
