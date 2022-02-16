package com.capspay.dto.timecard;

public class AutomationProjectEmployeeDto {
	
	private String ssn;
	private String firstName="";
	private String lastName;
	private String loanOut;
	private Integer clientId;
	private Integer projectId;
	private String union;
	private String occCode;
	private Integer locationId;
	private Integer hireLocationId;
	private String zip;
	
	private Integer contractId;
	private Integer contractUnionId;
	private Integer ContractUnionScheduleId;
	private Integer occupationId;
	private Integer clientEmpId;
	private Integer projectEmpId;
	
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
	public String getLastName() {
		return lastName;
	}
	public void setLastName(String lastName) {
		this.lastName = lastName;
	}
	public String getLoanOut() {
		return loanOut;
	}
	public void setLoanOut(String loanOut) {
		this.loanOut = loanOut;
	}
	public Integer getClientId() {
		return clientId;
	}
	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}
	public Integer getProjectId() {
		return projectId;
	}
	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}
	public String getUnion() {
		return union;
	}
	public void setUnion(String union) {
		this.union = union;
	}
	public String getOccCode() {
		return occCode;
	}
	public void setOccCode(String occCode) {
		this.occCode = occCode;
	}
	public Integer getLocationId() {
		return locationId;
	}
	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}
	public String getZip() {
		return zip;
	}
	public void setZip(String zip) {
		this.zip = zip;
	}
	public Integer getContractId() {
		return contractId;
	}
	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}
	public Integer getClientEmpId() {
		return clientEmpId;
	}
	public void setClientEmpId(Integer clientEmpId) {
		this.clientEmpId = clientEmpId;
	}
	public Integer getProjectEmpId() {
		return projectEmpId;
	}
	public void setProjectEmpId(Integer projectEmpId) {
		this.projectEmpId = projectEmpId;
	}
	public Integer getContractUnionId() {
		return contractUnionId;
	}
	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}
	public Integer getContractUnionScheduleId() {
		return ContractUnionScheduleId;
	}
	public void setContractUnionScheduleId(Integer contractUnionScheduleId) {
		ContractUnionScheduleId = contractUnionScheduleId;
	}
	public Integer getOccupationId() {
		return occupationId;
	}
	public void setOccupationId(Integer occupationId) {
		this.occupationId = occupationId;
	}
	public Integer getHireLocationId() {
		return hireLocationId;
	}
	public void setHireLocationId(Integer hireLocationId) {
		this.hireLocationId = hireLocationId;
	}
	
}
