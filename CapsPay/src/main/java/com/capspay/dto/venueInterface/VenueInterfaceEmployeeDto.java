package com.capspay.dto.venueInterface;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class VenueInterfaceEmployeeDto implements Serializable {

	private static final long serialVersionUID = 5410556059838092972L;

	private Integer interfaceEmployeeId;
	
	private Long interfaceBatchId;
	
	private String ssn;
	
	private String firstName;
	
	private String lastName;
	
	private String middleInitial;
	
	private String employeeType;
	
	private String fedId;
	
	private String corpName;
	
	private Date birthDate;
	
	private String address1;
	
	private String address2;
	
	private String city;
	
	private String state;

	private String zip;

	private String phone;
	
	private String gender;
	
	private String ethnicity;
	
	private String EEO1Class;
	
	private Date hireDate;
	
	private Date reHireDate;
	
	private Date serviceDate;
	
	private Date termDate;
	
	private String unionId;

	private String taxState;

	private String eligibleForRehire;
	
	private String maritalStatus;
	
	private Integer NumberOfAllowances;
	
	private Integer employeeId;
	
	private Integer projectEmployeeId;
	
	private Integer eorEmployeeId;
	
	private Integer eorLoanOutCorpId;
	
	private String status;
	
	private String message;
	
	private String misc1Info;
	
	private String misc2Info;
	
	private String misc3Info;
	
	private String misc4Info;
	
	private String department;
	
	private String teamArea;
	
	private String wtGlPr_Code;
	
	private BigDecimal payRate;
	
	private String performanceType;
	
	private String payFrequency;
	
	private String email;
	
	private String citizenStatus;
	
	private Integer deleted;
	
	private Integer updateCount;
	
	private Date createdDatetime;
	
	private Date updateDatetime;
	
	private Integer updateUser;

	public Integer getInterfaceEmployeeId() {
		return interfaceEmployeeId;
	}

	public void setInterfaceEmployeeId(Integer interfaceEmployeeId) {
		this.interfaceEmployeeId = interfaceEmployeeId;
	}

	public Long getInterfaceBatchId() {
		return interfaceBatchId;
	}

	public void setInterfaceBatchId(Long interfaceBatchId) {
		this.interfaceBatchId = interfaceBatchId;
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

	public String getLastName() {
		return lastName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public String getMiddleInitial() {
		return middleInitial;
	}

	public void setMiddleInitial(String middleInitial) {
		this.middleInitial = middleInitial;
	}

	public String getEmployeeType() {
		return employeeType;
	}

	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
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

	public Date getBirthDate() {
		return birthDate;
	}

	public void setBirthDate(Date birthDate) {
		this.birthDate = birthDate;
	}

	public String getAddress1() {
		return address1;
	}

	public void setAddress1(String address1) {
		this.address1 = address1;
	}

	public String getAddress2() {
		return address2;
	}

	public void setAddress2(String address2) {
		this.address2 = address2;
	}

	public String getCity() {
		return city;
	}

	public void setCity(String city) {
		this.city = city;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getZip() {
		return zip;
	}

	public void setZip(String zip) {
		this.zip = zip;
	}

	public String getPhone() {
		return phone;
	}

	public void setPhone(String phone) {
		this.phone = phone;
	}

	public String getGender() {
		return gender;
	}

	public void setGender(String gender) {
		this.gender = gender;
	}

	public String getEthnicity() {
		return ethnicity;
	}

	public void setEthnicity(String ethnicity) {
		this.ethnicity = ethnicity;
	}

	public String getEEO1Class() {
		return EEO1Class;
	}

	public void setEEO1Class(String eEO1Class) {
		EEO1Class = eEO1Class;
	}

	public Date getHireDate() {
		return hireDate;
	}

	public void setHireDate(Date hireDate) {
		this.hireDate = hireDate;
	}

	public Date getReHireDate() {
		return reHireDate;
	}

	public void setReHireDate(Date reHireDate) {
		this.reHireDate = reHireDate;
	}

	public Date getServiceDate() {
		return serviceDate;
	}

	public void setServiceDate(Date serviceDate) {
		this.serviceDate = serviceDate;
	}

	public Date getTermDate() {
		return termDate;
	}

	public void setTermDate(Date termDate) {
		this.termDate = termDate;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public String getTaxState() {
		return taxState;
	}

	public void setTaxState(String taxState) {
		this.taxState = taxState;
	}

	public String getEligibleForRehire() {
		return eligibleForRehire;
	}

	public void setEligibleForRehire(String eligibleForRehire) {
		this.eligibleForRehire = eligibleForRehire;
	}

	public String getMaritalStatus() {
		return maritalStatus;
	}

	public void setMaritalStatus(String maritalStatus) {
		this.maritalStatus = maritalStatus;
	}

	public Integer getNumberOfAllowances() {
		return NumberOfAllowances;
	}

	public void setNumberOfAllowances(Integer numberOfAllowances) {
		NumberOfAllowances = numberOfAllowances;
	}

	public Integer getEmployeeId() {
		return employeeId;
	}

	public void setEmployeeId(Integer employeeId) {
		this.employeeId = employeeId;
	}

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Integer getEorLoanOutCorpId() {
		return eorLoanOutCorpId;
	}

	public void setEorLoanOutCorpId(Integer eorLoanOutCorpId) {
		this.eorLoanOutCorpId = eorLoanOutCorpId;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public String getMisc1Info() {
		return misc1Info;
	}

	public void setMisc1Info(String misc1Info) {
		this.misc1Info = misc1Info;
	}

	public String getMisc2Info() {
		return misc2Info;
	}

	public void setMisc2Info(String misc2Info) {
		this.misc2Info = misc2Info;
	}

	public String getMisc3Info() {
		return misc3Info;
	}

	public void setMisc3Info(String misc3Info) {
		this.misc3Info = misc3Info;
	}

	public String getMisc4Info() {
		return misc4Info;
	}

	public void setMisc4Info(String misc4Info) {
		this.misc4Info = misc4Info;
	}

	public String getDepartment() {
		return department;
	}

	public void setDepartment(String department) {
		this.department = department;
	}

	public String getTeamArea() {
		return teamArea;
	}

	public void setTeamArea(String teamArea) {
		this.teamArea = teamArea;
	}

	public String getWtGlPr_Code() {
		return wtGlPr_Code;
	}

	public void setWtGlPr_Code(String wtGlPr_Code) {
		this.wtGlPr_Code = wtGlPr_Code;
	}

	public BigDecimal getPayRate() {
		return payRate;
	}

	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}

	public String getPerformanceType() {
		return performanceType;
	}

	public void setPerformanceType(String performanceType) {
		this.performanceType = performanceType;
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

	public String getCitizenStatus() {
		return citizenStatus;
	}

	public void setCitizenStatus(String citizenStatus) {
		this.citizenStatus = citizenStatus;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getCreatedDatetime() {
		return createdDatetime;
	}

	public void setCreatedDatetime(Date createdDatetime) {
		this.createdDatetime = createdDatetime;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	
}
