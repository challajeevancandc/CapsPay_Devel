package com.capspay.dto.eor;

import java.io.Serializable;

public class EorEmployeeDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer eorId;
	private Integer eorEmployeeId;
	private String lastName;
	private String firstName;
	private String middleInitial;
	private String title;
	private String ssn;
	private String gender;
	private Integer employeeTypeId;
	private Integer eorLoanOutCorpId;
	private String hireDate;
	private String birthDate;
	private String status;
	private String citizenStatus;
	private String ethnicity;
	private String payFrequency;
	private String email;
	private String phone1;
	private String phone2;
	private String homeVenue;
	private String homeDivision;
	private String homeDepartment;
	private Integer isPayToAgent;
	private Integer isExpenseOnSepCheck;
	private Integer agentId;
	private String termDate;
	private Integer isDeleted;
	private String fullAddress;
	private String corporationName;
	private String state;
	private String employeeType;
    private String country;

	private Integer alternateEmployeeId;
	public String getState() {
		return state;
	}
	public void setState(String state) {
		this.state = state;
	}
	public String getEmployeeType() {
		return employeeType;
	}
	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}
	public Integer getEorId() {
		return eorId;
	}
	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}
	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}
	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}
	public String getLastName() {
		return lastName;
	}
	public void setLastName(String lastName) {
		this.lastName = lastName;
	}
	public String getFirstName() {
		return firstName;
	}
	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}
	public String getMiddleInitial() {
		return middleInitial;
	}
	public void setMiddleInitial(String middleInitial) {
		this.middleInitial = middleInitial;
	}
	public String getTitle() {
		return title;
	}
	public void setTitle(String title) {
		this.title = title;
	}
	public String getSsn() {
		return ssn;
	}
	public void setSsn(String ssn) {
		this.ssn = ssn;
	}
	public String getGender() {
		return gender;
	}
	public void setGender(String gender) {
		this.gender = gender;
	}
	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}
	public void setEmployeeTypeId(Integer employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}
	public Integer getEorLoanOutCorpId() {
		return eorLoanOutCorpId;
	}
	public void setEorLoanOutCorpId(Integer eorLoanOutCorpId) {
		this.eorLoanOutCorpId = eorLoanOutCorpId;
	}
	public String getHireDate() {
		return hireDate;
	}
	public void setHireDate(String hireDate) {
		this.hireDate = hireDate;
	}
	public String getBirthDate() {
		return birthDate;
	}
	public void setBirthDate(String birthDate) {
		this.birthDate = birthDate;
	}
	public String getStatus() {
		return status;
	}
	public void setStatus(String status) {
		this.status = status;
	}
	public String getCitizenStatus() {
		return citizenStatus;
	}
	public void setCitizenStatus(String citizenStatus) {
		this.citizenStatus = citizenStatus;
	}
	public String getEthnicity() {
		return ethnicity;
	}
	public void setEthnicity(String ethnicity) {
		this.ethnicity = ethnicity;
	}
	public String getPayFrequency() {
		return payFrequency;
	}
	public void setPayFrequency(String payFrequency) {
		this.payFrequency = payFrequency;
	}
	public String getEmail() {
		return email;
	}
	public void setEmail(String email) {
		this.email = email;
	}
	public String getPhone1() {
		return phone1;
	}
	public void setPhone1(String phone1) {
		this.phone1 = phone1;
	}
	public String getPhone2() {
		return phone2;
	}
	public void setPhone2(String phone2) {
		this.phone2 = phone2;
	}
	public String getHomeVenue() {
		return homeVenue;
	}
	public void setHomeVenue(String homeVenue) {
		this.homeVenue = homeVenue;
	}
	public String getHomeDivision() {
		return homeDivision;
	}
	public void setHomeDivision(String homeDivision) {
		this.homeDivision = homeDivision;
	}
	public String getHomeDepartment() {
		return homeDepartment;
	}
	public void setHomeDepartment(String homeDepartment) {
		this.homeDepartment = homeDepartment;
	}
	public Integer getIsPayToAgent() {
		return isPayToAgent;
	}
	public void setIsPayToAgent(Integer isPayToAgent) {
		this.isPayToAgent = isPayToAgent;
	}
	public Integer getIsExpenseOnSepCheck() {
		return isExpenseOnSepCheck;
	}
	public void setIsExpenseOnSepCheck(Integer isExpenseOnSepCheck) {
		this.isExpenseOnSepCheck = isExpenseOnSepCheck;
	}
	public Integer getAgentId() {
		return agentId;
	}
	public void setAgentId(Integer agentId) {
		this.agentId = agentId;
	}
	public String getTermDate() {
		return termDate;
	}
	public void setTermDate(String termDate) {
		this.termDate = termDate;
	}
	public Integer getIsDeleted() {
		return isDeleted;
	}
	public void setIsDeleted(Integer isDeleted) {
		this.isDeleted = isDeleted;
	}
	public String getFullAddress() {
		return fullAddress;
	}
	public void setFullAddress(String fullAddress) {
		this.fullAddress = fullAddress;
	}
	public String getCorporationName() {
		return corporationName;
	}
	public void setCorporationName(String corporationName) {
		this.corporationName = corporationName;
	}

	public Integer getAlternateEmployeeId() {
		return alternateEmployeeId;
	}

	public void setAlternateEmployeeId(Integer alternateEmployeeId) {
		this.alternateEmployeeId = alternateEmployeeId;
	}

    public String getCountry() {
        return country;
    }
    public void setCountry(String country) {
        this.country = country;
    }
}