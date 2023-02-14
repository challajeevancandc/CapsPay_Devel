package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;

import com.capspay.utils.ApplicationConstants;

public class W4FormDto implements Serializable {

	private static final long serialVersionUID = 1L;
	//private Long eorEmployeeCurrentW4FederalId;
    private Integer eorId;
    private Integer employeeTypeId;    
    private Integer eorEmployeeId;
    private Integer eorEmployeeMasterId;
    private String filingStatus;
    private BigDecimal extraWithholding;    
    private Integer isMultipleJobs;    
    private BigDecimal dependentAmounts;
    private BigDecimal otherIncome;
    private BigDecimal deductions;
    private String employeeType = ApplicationConstants.EMPTY_STRING;
    private Integer isFwtExempt;
    private String exemptExpiry;
    private String dateOfEmployment;
    private String employerIdentificationNumber;
    private Integer deleted=0;
    private Integer updateUser;
    
    //W4 Personal Details
    private String ssn;
    private String lastName;
    private String firstName;
    private String middleInitial;
    private String AddressLine1;
	private String AddressLine2;
	private String City;
	private String State;
	private String Country;
	private String Zip;
	
	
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
	public String getFilingStatus() {
		return filingStatus;
	}
	public void setFilingStatus(String filingStatus) {
		this.filingStatus = filingStatus;
	}
	public BigDecimal getExtraWithholding() {
		return extraWithholding;
	}
	public void setExtraWithholding(BigDecimal extraWithholding) {
		this.extraWithholding = extraWithholding;
	}
	public Integer getIsMultipleJobs() {
		return isMultipleJobs;
	}
	public void setIsMultipleJobs(Integer isMultipleJobs) {
		this.isMultipleJobs = isMultipleJobs;
	}
	public BigDecimal getDependentAmounts() {
		return dependentAmounts;
	}
	public void setDependentAmounts(BigDecimal dependentAmounts) {
		this.dependentAmounts = dependentAmounts;
	}
	public BigDecimal getOtherIncome() {
		return otherIncome;
	}
	public void setOtherIncome(BigDecimal otherIncome) {
		this.otherIncome = otherIncome;
	}
	public BigDecimal getDeductions() {
		return deductions;
	}
	public void setDeductions(BigDecimal deductions) {
		this.deductions = deductions;
	}
	public String getEmployeeType() {
		return employeeType;
	}
	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}
	public Integer getIsFwtExempt() {
		return isFwtExempt;
	}
	public void setIsFwtExempt(Integer isFwtExempt) {
		this.isFwtExempt = isFwtExempt;
	}
	public String getExemptExpiry() {
		return exemptExpiry;
	}
	public void setExemptExpiry(String exemptExpiry) {
		this.exemptExpiry = exemptExpiry;
	}		
	public String getDateOfEmployment() {
		return dateOfEmployment;
	}
	public void setDateOfEmployment(String dateOfEmployment) {
		this.dateOfEmployment = dateOfEmployment;
	}
	public String getEmployerIdentificationNumber() {
		return employerIdentificationNumber;
	}
	public void setEmployerIdentificationNumber(String employerIdentificationNumber) {
		this.employerIdentificationNumber = employerIdentificationNumber;
	}
	public Integer getDeleted() {
		return deleted;
	}
	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}
	public Integer getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	public String getSsn() {
		return ssn;
	}
	public void setSsn(String ssn) {
		this.ssn = ssn;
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
	public String getAddressLine1() {
		return AddressLine1;
	}
	public void setAddressLine1(String addressLine1) {
		AddressLine1 = addressLine1;
	}
	public String getAddressLine2() {
		return AddressLine2;
	}
	public void setAddressLine2(String addressLine2) {
		AddressLine2 = addressLine2;
	}
	public String getCity() {
		return City;
	}
	public void setCity(String city) {
		City = city;
	}
	public String getState() {
		return State;
	}
	public void setState(String state) {
		State = state;
	}
	public String getCountry() {
		return Country;
	}
	public void setCountry(String country) {
		Country = country;
	}
	public String getZip() {
		return Zip;
	}
	public void setZip(String zip) {
		Zip = zip;
	}	
}
