package com.capspay.dto.eor;

public class EorEmployeeMappingDataDto 
{

	private Integer eorEmployeeId;
	private Integer eorEmployeeMasterId;
	private Integer eorId;
	private String ssn;
	private Integer pEorEmployeeAddressId;
	private Integer employeeTypeId;
	private Integer eorEmployeeCorporationId;
	private Long eorEmployeeW4FederalId;
	private Long eorEmployeeCurrentW4FederalId;
	private Long eorEmployeeEmergencyContactId;
	private Integer mailingEorEmployeeAddressId;
	private String exceptionMessage;
	private String source;
	private String employeeStatus;
	
	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}
	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}
	public Integer getEorEmployeeMasterId() {
		return eorEmployeeMasterId;
	}
	public void setEorEmployeeMasterId(Integer eorEmployeeMasterId) {
		this.eorEmployeeMasterId = eorEmployeeMasterId;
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
	public Integer getpEorEmployeeAddressId() {
		return pEorEmployeeAddressId;
	}
	public void setpEorEmployeeAddressId(Integer pEorEmployeeAddressId) {
		this.pEorEmployeeAddressId = pEorEmployeeAddressId;
	}
	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}
	public void setEmployeeTypeId(Integer employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}
	public Integer getEorEmployeeCorporationId() {
		return eorEmployeeCorporationId;
	}
	public void setEorEmployeeCorporationId(Integer eorEmployeeCorporationId) {
		this.eorEmployeeCorporationId = eorEmployeeCorporationId;
	}
	public Long getEorEmployeeW4FederalId() {
		return eorEmployeeW4FederalId;
	}
	public void setEorEmployeeW4FederalId(Long eorEmployeeW4FederalId) {
		this.eorEmployeeW4FederalId = eorEmployeeW4FederalId;
	}
	public Long getEorEmployeeEmergencyContactId() {
		return eorEmployeeEmergencyContactId;
	}
	public void setEorEmployeeEmergencyContactId(Long eorEmployeeEmergencyContactId) {
		this.eorEmployeeEmergencyContactId = eorEmployeeEmergencyContactId;
	}
	public Integer getMailingEorEmployeeAddressId() {
		return mailingEorEmployeeAddressId;
	}
	public void setMailingEorEmployeeAddressId(Integer mailingEorEmployeeAddressId) {
		this.mailingEorEmployeeAddressId = mailingEorEmployeeAddressId;
	}
	public Long getEorEmployeeCurrentW4FederalId() {
		return eorEmployeeCurrentW4FederalId;
	}
	public void setEorEmployeeCurrentW4FederalId(Long eorEmployeeCurrentW4FederalId) {
		this.eorEmployeeCurrentW4FederalId = eorEmployeeCurrentW4FederalId;
	}
	public String getExceptionMessage() {
		return exceptionMessage;
	}
	public void setExceptionMessage(String exceptionMessage) {
		this.exceptionMessage = exceptionMessage;
	}

	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
	}

	public String getEmployeeStatus() {
		return employeeStatus;
	}
	public void setEmployeeStatus(String employeeStatus) {
		this.employeeStatus = employeeStatus;
	}
}
