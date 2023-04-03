package com.capspay.dto.eor;

import java.io.Serializable;

import com.capspay.utils.ApplicationConstants;

public class W9FormDto implements Serializable{
	
	private static final long serialVersionUID = 1L;
	private Integer eorEmployeeId;
    private Integer eorEmployeeMasterId;
    private Integer eorId;
    private String ssn;
    private String employeeStatus = ApplicationConstants.EMPTY_STRING;
    private String lastName;
    private String firstName;
    private String middleInitial;
    private String gender;
    private String citizenStatus;
    private Integer employeeTypeId;
    private String employeeType = ApplicationConstants.EMPTY_STRING;
    private String corpType;
    private Integer exemptPayeeCode;
    private Integer FATCAReportingCode;
    private String birthDate;
    private String email;
    private String phone1;
    private String phone2;
    private String payFrequency;
    private Integer updateUser;
    private String source;
    private String exceptionMessage;
    private Integer deleted=0;
    
    /* Permanent Address fields */
    private String addressLine1;
	private String addressLine2;
	private String city;
	private String state;
	private String country;
	private String zip;
	private Integer isReviewRequired = 0;
	private Integer isSkipped = 0;	
	
	private EorEmployeeCorporationDto eorEmployeeCorporationDto;
	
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
	public String getEmployeeStatus() {
		return employeeStatus;
	}
	public void setEmployeeStatus(String employeeStatus) {
		this.employeeStatus = employeeStatus;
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
	public String getGender() {
		return gender;
	}
	public void setGender(String gender) {
		this.gender = gender;
	}
	public String getCitizenStatus() {
		return citizenStatus;
	}
	public void setCitizenStatus(String citizenStatus) {
		this.citizenStatus = citizenStatus;
	}
	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}
	public void setEmployeeTypeId(Integer employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}
	public String getEmployeeType() {
		return employeeType;
	}
	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}	
	public String getCorpType() {
		return corpType;
	}
	public void setCorpType(String corpType) {
		this.corpType = corpType;
	}
	public Integer getExemptPayeeCode() {
		return exemptPayeeCode;
	}
	public void setExemptPayeeCode(Integer exemptPayeeCode) {
		this.exemptPayeeCode = exemptPayeeCode;
	}
	public Integer getFATCAReportingCode() {
		return FATCAReportingCode;
	}
	public void setFATCAReportingCode(Integer fATCAReportingCode) {
		FATCAReportingCode = fATCAReportingCode;
	}	
	public String getBirthDate() {
		return birthDate;
	}
	public void setBirthDate(String birthDate) {
		this.birthDate = birthDate;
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
	public String getPayFrequency() {
		return payFrequency;
	}
	public void setPayFrequency(String payFrequency) {
		this.payFrequency = payFrequency;
	}
	public Integer getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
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
	public Integer getDeleted() {
		return deleted;
	}
	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}
	public EorEmployeeCorporationDto getEorEmployeeCorporationDto() {
		return eorEmployeeCorporationDto;
	}
	public void setEorEmployeeCorporationDto(EorEmployeeCorporationDto eorEmployeeCorporationDto) {
		this.eorEmployeeCorporationDto = eorEmployeeCorporationDto;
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
}
