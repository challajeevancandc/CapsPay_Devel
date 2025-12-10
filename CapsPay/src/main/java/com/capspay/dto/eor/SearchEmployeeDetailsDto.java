package com.capspay.dto.eor;

public class SearchEmployeeDetailsDto {
	
	private String ssn;
	private Integer eorId ;
	private Integer employeeTypeId ;
	private String firstName;
	private String lastName;
	private String last4SSN;
	private String fEIN;
    private Integer clientId;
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
	public String getLast4SSN() {
		return last4SSN;
	}
	public void setLast4SSN(String last4ssn) {
		last4SSN = last4ssn;
	}
	public String getfEIN() {
		return fEIN;
	}
	public void setfEIN(String fEIN) {
		this.fEIN = fEIN;
	}

    public Integer getClientId() {
        return clientId;
    }

    public void setClientId(Integer clientId) {
        this.clientId = clientId;
    }
}
