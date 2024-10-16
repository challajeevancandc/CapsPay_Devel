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
    private String source;
    private String exceptionMessage;
    
    //W4 Personal Details
    private String ssn;
    private String lastName;
    private String firstName;
    private String middleInitial;
    private String addressLine1;
	private String addressLine2;
	private String city;
	private String state;
	private String country;
	private String zip;
	private Integer isReviewRequired = 0;
	private Integer isSkipped = 0;
	private Integer isSameAsPermanentAddress = 0;
	
	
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
	public String getSource() {
		return source;
	}
	public void setSource(String source) {
		this.source = source;
	}
	public String getExceptionMessage() {
		return exceptionMessage;
	}
	public void setExceptionMessage(String exceptionMessage) {
		this.exceptionMessage = exceptionMessage;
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
		return addressLine1;
	}
	public void setAddressLine1(String addressLine1) {
		this.addressLine1 = addressLine1;
	}
	public String getAddressLine2() {
		return addressLine2;
	}
	public void setAddressLine2(String addressLine2) {
		this.addressLine2 = addressLine2;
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
	public String getCountry() {
		return country;
	}
	public void setCountry(String country) {
		this.country = country;
	}
	public String getZip() {
		return zip;
	}
	public void setZip(String zip) {
		this.zip = zip;
	}
	public Integer getIsReviewRequired() {
		return isReviewRequired;
	}
	public void setIsReviewRequired(Integer isReviewRequired) {
		this.isReviewRequired = isReviewRequired;
	}
	public Integer getIsSkipped() {
		return isSkipped;
	}
	public void setIsSkipped(Integer isSkipped) {
		this.isSkipped = isSkipped;
	}

	public Integer getIsSameAsPermanentAddress() {return isSameAsPermanentAddress;}

	public void setIsSameAsPermanentAddress(Integer isSameAsPermanentAddress) {this.isSameAsPermanentAddress = isSameAsPermanentAddress;}
}
