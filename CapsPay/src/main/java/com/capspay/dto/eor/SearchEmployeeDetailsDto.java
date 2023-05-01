package com.capspay.dto.eor;

public class SearchEmployeeDetailsDto {
	
	private String ssn;
	private Integer eorId ;
	private Integer employeeTypeId ;
	
	
	public String getSsn() {
		return ssn;
	}
	public void setSsn(String ssn) {
		this.ssn = ssn;
	}
	public Integer getEorId() {
		return eorId;
	}
	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}
	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}
	public void setEmployeeTypeId(Integer employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}
	
	
	

}
