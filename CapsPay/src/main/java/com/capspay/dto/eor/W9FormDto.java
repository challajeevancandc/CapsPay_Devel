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
    private Integer employeeTypeId;
    private String employeeType = ApplicationConstants.EMPTY_STRING;
    private String corpTypeW9;
    private String corpTypeCombined;    
    private String payFrequency;
    private Integer updateUser;
    private String source;
	private Integer isReviewRequired = 0;
	private Integer isSkipped = 0;	
	private String notes;
	private Integer isValidSignature;
	private Integer isLOIReceived;
	private Integer isLOISignature;
	private Integer isIRSReceived;
	private Integer is1065TRFReceived;
	private String comments;
	private OnboardingEorEmployeeCorporationDto onboardingEorEmployeeCorporationDto;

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

	public String getCorpTypeW9() {
		return corpTypeW9;
	}

	public void setCorpTypeW9(String corpTypeW9) {
		this.corpTypeW9 = corpTypeW9;
	}

	public String getCorpTypeCombined() {
		return corpTypeCombined;
	}

	public void setCorpTypeCombined(String corpTypeCombined) {
		this.corpTypeCombined = corpTypeCombined;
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

	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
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

	public String getNotes() {
		return notes;
	}

	public void setNotes(String notes) {
		this.notes = notes;
	}

	public Integer getIsValidSignature() {
		return isValidSignature;
	}

	public void setIsValidSignature(Integer isValidSignature) {
		this.isValidSignature = isValidSignature;
	}
	
	public Integer getIsLOIReceived() {
		return isLOIReceived;
	}

	public void setIsLOIReceived(Integer isLOIReceived) {
		this.isLOIReceived = isLOIReceived;
	}

	public Integer getIsLOISignature() {
		return isLOISignature;
	}

	public void setIsLOISignature(Integer isLOISignature) {
		this.isLOISignature = isLOISignature;
	}

	public Integer getIsIRSReceived() {
		return isIRSReceived;
	}

	public void setIsIRSReceived(Integer isIRSReceived) {
		this.isIRSReceived = isIRSReceived;
	}

	public Integer getIs1065TRFReceived() {
		return is1065TRFReceived;
	}

	public void setIs1065TRFReceived(Integer is1065trfReceived) {
		is1065TRFReceived = is1065trfReceived;
	}

	public String getComments() {
		return comments;
	}

	public void setComments(String comments) {
		this.comments = comments;
	}

	public OnboardingEorEmployeeCorporationDto getOnboardingEorEmployeeCorporationDto() {
		return onboardingEorEmployeeCorporationDto;
	}

	public void setOnboardingEorEmployeeCorporationDto(
			OnboardingEorEmployeeCorporationDto onboardingEorEmployeeCorporationDto) {
		this.onboardingEorEmployeeCorporationDto = onboardingEorEmployeeCorporationDto;
	}
}
