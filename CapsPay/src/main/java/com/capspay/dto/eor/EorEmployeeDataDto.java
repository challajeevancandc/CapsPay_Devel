package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class EorEmployeeDataDto implements Serializable {

	private static final long serialVersionUID = 7566433583258245470L;

	private Integer eorEmployeeId;
	private Integer eorId;
	private String ssn;
	private String employeeStatus;
	private String termDate;
	private String lastName;
	private String firstName;
	private String middleInitial;
	private String gender;
	private String citizenStatus;
	private Integer employeeTypeId;
	private String employeeType;
//	private Integer eorLoanOutCorpId;
	private Integer isAllowFedW4Override;
	private String nraExpiryDate;
	private String birthDate;
	private String eorHireDate;
	private String ethnicity;
	private String email;
	private String phone1;
	private String phone2;
	private Integer isPayToAgent;
	private Integer agentId;
	private String agentName;
	private String agentNum;
	private String warningMessage;
	private String payFrequency;
	private Integer isExpenseOnSepCheck;
	private String checkMemo;
	private String homeVenue;
	private String homeDivision;
	private String homeDepartment;
	private Integer clientId;
	private String clientName;
	private String clientHireDate;
	private String rehireDate;
	private Integer isSsnVerified;
	private Integer deleted;
	private Integer updateCount;
	private Integer updateUser;
	private String userId;
	private Date updateDatetime;

	/* Permanent Address fields */
	private Integer pEorEmployeeAddressId;
	private String pAddressType;
	private String pEffectiveDate;
	private String pAddressLine1;
	private String pAddressLine2;
	private String pCity;
	private String pState;
	private String pCountry;
	private String pZip;
	private String pAddressGeocode;
	private String pMunicipalityCode;
	private String pSchoolDistrictCode;
	private String pTransitDistrictCode;
	private Integer pIsMailingActive;
	private Integer pDeleted;
	private Integer pUpdateCount;
	private String pUserId;
	private Date pUpdateDatetime;

	/* Mailing Address fields */
	private Integer mailingEorEmployeeAddressId;
	private String mailingAddressType;
	private String mailingEffectiveDate;
	private String mailingAddressLine1;
	private String mailingAddressLine2;
	private String mailingCity;
	private String mailingState;
	private String mailingCountry;
	private String mailingZip;
	private String mailingAddressGeocode;
	private String mailingMunicipalityCode;
	private String mailingSchoolDistrictCode;
	private String mailingTransitDistrictCode;
	private Integer mailingIsMailingActive;
	private Integer mailingDeleted;
	private Integer mailingUpdateCount;
	private String mailingUserId;
	private Date mailingUpdateDatetime;

	/* W4 Federal fields */
	private Long eorEmployeeW4FedId;
	private String filingStatus;
	private Integer numAllowances;
	private BigDecimal additionalWh;
	private Integer isFwtExempt;
	private String exemptExpiry;
	private Integer isSuiResState;
	private Integer isSpecifySuiState;
	private String suiState;
	private String effectiveDate;
	private Integer isIrsStatusLock;
	private Integer w4FedDeleted;
	private Integer w4FedUpdateCount;
	private String w4FedUserId;
	private Date w4FedUpdateDatetime;

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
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

	public String getTermDate() {
		return termDate;
	}

	public void setTermDate(String termDate) {
		this.termDate = termDate;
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

	public Integer getIsAllowFedW4Override() {
		return isAllowFedW4Override;
	}

	public void setIsAllowFedW4Override(Integer isAllowFedW4Override) {
		this.isAllowFedW4Override = isAllowFedW4Override;
	}

	public String getNraExpiryDate() {
		return nraExpiryDate;
	}

	public void setNraExpiryDate(String nraExpiryDate) {
		this.nraExpiryDate = nraExpiryDate;
	}

	public String getBirthDate() {
		return birthDate;
	}

	public void setBirthDate(String birthDate) {
		this.birthDate = birthDate;
	}

	public String getEorHireDate() {
		return eorHireDate;
	}

	public void setEorHireDate(String eorHireDate) {
		this.eorHireDate = eorHireDate;
	}

	public String getEthnicity() {
		return ethnicity;
	}

	public void setEthnicity(String ethnicity) {
		this.ethnicity = ethnicity;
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

	public Integer getIsPayToAgent() {
		return isPayToAgent;
	}

	public void setIsPayToAgent(Integer isPayToAgent) {
		this.isPayToAgent = isPayToAgent;
	}

	public Integer getAgentId() {
		return agentId;
	}

	public void setAgentId(Integer agentId) {
		this.agentId = agentId;
	}

	public String getAgentName() {
		return agentName;
	}

	public void setAgentName(String agentName) {
		this.agentName = agentName;
	}

	public String getAgentNum() {
		return agentNum;
	}

	public void setAgentNum(String agentNum) {
		this.agentNum = agentNum;
	}

	public String getWarningMessage() {
		return warningMessage;
	}

	public void setWarningMessage(String warningMessage) {
		this.warningMessage = warningMessage;
	}

	public String getPayFrequency() {
		return payFrequency;
	}

	public void setPayFrequency(String payFrequency) {
		this.payFrequency = payFrequency;
	}

	public Integer getIsExpenseOnSepCheck() {
		return isExpenseOnSepCheck;
	}

	public void setIsExpenseOnSepCheck(Integer isExpenseOnSepCheck) {
		this.isExpenseOnSepCheck = isExpenseOnSepCheck;
	}

	public String getCheckMemo() {
		return checkMemo;
	}

	public void setCheckMemo(String checkMemo) {
		this.checkMemo = checkMemo;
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

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getClientHireDate() {
		return clientHireDate;
	}

	public void setClientHireDate(String clientHireDate) {
		this.clientHireDate = clientHireDate;
	}

	public String getRehireDate() {
		return rehireDate;
	}

	public void setRehireDate(String rehireDate) {
		this.rehireDate = rehireDate;
	}

	public Integer getIsSsnVerified() {
		return isSsnVerified;
	}

	public void setIsSsnVerified(Integer isSsnVerified) {
		this.isSsnVerified = isSsnVerified;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getpEorEmployeeAddressId() {
		return pEorEmployeeAddressId;
	}

	public void setpEorEmployeeAddressId(Integer pEorEmployeeAddressId) {
		this.pEorEmployeeAddressId = pEorEmployeeAddressId;
	}

	public String getpAddressType() {
		return pAddressType;
	}

	public void setpAddressType(String pAddressType) {
		this.pAddressType = pAddressType;
	}

	public String getpEffectiveDate() {
		return pEffectiveDate;
	}

	public void setpEffectiveDate(String pEffectiveDate) {
		this.pEffectiveDate = pEffectiveDate;
	}

	public String getpAddressLine1() {
		return pAddressLine1;
	}

	public void setpAddressLine1(String pAddressLine1) {
		this.pAddressLine1 = pAddressLine1;
	}

	public String getpAddressLine2() {
		return pAddressLine2;
	}

	public void setpAddressLine2(String pAddressLine2) {
		this.pAddressLine2 = pAddressLine2;
	}

	public String getpCity() {
		return pCity;
	}

	public void setpCity(String pCity) {
		this.pCity = pCity;
	}

	public String getpState() {
		return pState;
	}

	public void setpState(String pState) {
		this.pState = pState;
	}

	public String getpCountry() {
		return pCountry;
	}

	public void setpCountry(String pCountry) {
		this.pCountry = pCountry;
	}

	public String getpZip() {
		return pZip;
	}

	public void setpZip(String pZip) {
		this.pZip = pZip;
	}

	public String getpAddressGeocode() {
		return pAddressGeocode;
	}

	public void setpAddressGeocode(String pAddressGeocode) {
		this.pAddressGeocode = pAddressGeocode;
	}

	public String getpMunicipalityCode() {
		return pMunicipalityCode;
	}

	public void setpMunicipalityCode(String pMunicipalityCode) {
		this.pMunicipalityCode = pMunicipalityCode;
	}

	public String getpSchoolDistrictCode() {
		return pSchoolDistrictCode;
	}

	public void setpSchoolDistrictCode(String pSchoolDistrictCode) {
		this.pSchoolDistrictCode = pSchoolDistrictCode;
	}

	public String getpTransitDistrictCode() {
		return pTransitDistrictCode;
	}

	public void setpTransitDistrictCode(String pTransitDistrictCode) {
		this.pTransitDistrictCode = pTransitDistrictCode;
	}

	public Integer getpIsMailingActive() {
		return pIsMailingActive;
	}

	public void setpIsMailingActive(Integer pIsMailingActive) {
		this.pIsMailingActive = pIsMailingActive;
	}

	public Integer getpDeleted() {
		return pDeleted;
	}

	public void setpDeleted(Integer pDeleted) {
		this.pDeleted = pDeleted;
	}

	public Integer getpUpdateCount() {
		return pUpdateCount;
	}

	public void setpUpdateCount(Integer pUpdateCount) {
		this.pUpdateCount = pUpdateCount;
	}

	public String getpUserId() {
		return pUserId;
	}

	public void setpUserId(String pUserId) {
		this.pUserId = pUserId;
	}

	public Date getpUpdateDatetime() {
		return pUpdateDatetime;
	}

	public void setpUpdateDatetime(Date pUpdateDatetime) {
		this.pUpdateDatetime = pUpdateDatetime;
	}

	public Integer getMailingEorEmployeeAddressId() {
		return mailingEorEmployeeAddressId;
	}

	public void setMailingEorEmployeeAddressId(
			Integer mailingEorEmployeeAddressId) {
		this.mailingEorEmployeeAddressId = mailingEorEmployeeAddressId;
	}

	public String getMailingAddressType() {
		return mailingAddressType;
	}

	public void setMailingAddressType(String mailingAddressType) {
		this.mailingAddressType = mailingAddressType;
	}

	public String getMailingEffectiveDate() {
		return mailingEffectiveDate;
	}

	public void setMailingEffectiveDate(String mailingEffectiveDate) {
		this.mailingEffectiveDate = mailingEffectiveDate;
	}

	public String getMailingAddressLine1() {
		return mailingAddressLine1;
	}

	public void setMailingAddressLine1(String mailingAddressLine1) {
		this.mailingAddressLine1 = mailingAddressLine1;
	}

	public String getMailingAddressLine2() {
		return mailingAddressLine2;
	}

	public void setMailingAddressLine2(String mailingAddressLine2) {
		this.mailingAddressLine2 = mailingAddressLine2;
	}

	public String getMailingCity() {
		return mailingCity;
	}

	public void setMailingCity(String mailingCity) {
		this.mailingCity = mailingCity;
	}

	public String getMailingState() {
		return mailingState;
	}

	public void setMailingState(String mailingState) {
		this.mailingState = mailingState;
	}

	public String getMailingCountry() {
		return mailingCountry;
	}

	public void setMailingCountry(String mailingCountry) {
		this.mailingCountry = mailingCountry;
	}

	public String getMailingZip() {
		return mailingZip;
	}

	public void setMailingZip(String mailingZip) {
		this.mailingZip = mailingZip;
	}

	public String getMailingAddressGeocode() {
		return mailingAddressGeocode;
	}

	public void setMailingAddressGeocode(String mailingAddressGeocode) {
		this.mailingAddressGeocode = mailingAddressGeocode;
	}

	public String getMailingMunicipalityCode() {
		return mailingMunicipalityCode;
	}

	public void setMailingMunicipalityCode(String mailingMunicipalityCode) {
		this.mailingMunicipalityCode = mailingMunicipalityCode;
	}

	public String getMailingSchoolDistrictCode() {
		return mailingSchoolDistrictCode;
	}

	public void setMailingSchoolDistrictCode(String mailingSchoolDistrictCode) {
		this.mailingSchoolDistrictCode = mailingSchoolDistrictCode;
	}

	public String getMailingTransitDistrictCode() {
		return mailingTransitDistrictCode;
	}

	public void setMailingTransitDistrictCode(String mailingTransitDistrictCode) {
		this.mailingTransitDistrictCode = mailingTransitDistrictCode;
	}

	public Integer getMailingIsMailingActive() {
		return mailingIsMailingActive;
	}

	public void setMailingIsMailingActive(Integer mailingIsMailingActive) {
		this.mailingIsMailingActive = mailingIsMailingActive;
	}

	public Integer getMailingDeleted() {
		return mailingDeleted;
	}

	public void setMailingDeleted(Integer mailingDeleted) {
		this.mailingDeleted = mailingDeleted;
	}

	public Integer getMailingUpdateCount() {
		return mailingUpdateCount;
	}

	public void setMailingUpdateCount(Integer mailingUpdateCount) {
		this.mailingUpdateCount = mailingUpdateCount;
	}

	public String getMailingUserId() {
		return mailingUserId;
	}

	public void setMailingUserId(String mailingUserId) {
		this.mailingUserId = mailingUserId;
	}

	public Date getMailingUpdateDatetime() {
		return mailingUpdateDatetime;
	}

	public void setMailingUpdateDatetime(Date mailingUpdateDatetime) {
		this.mailingUpdateDatetime = mailingUpdateDatetime;
	}

	public Long getEorEmployeeW4FedId() {
		return eorEmployeeW4FedId;
	}

	public void setEorEmployeeW4FedId(Long eorEmployeeW4FedId) {
		this.eorEmployeeW4FedId = eorEmployeeW4FedId;
	}

	public String getFilingStatus() {
		return filingStatus;
	}

	public void setFilingStatus(String filingStatus) {
		this.filingStatus = filingStatus;
	}

	public Integer getNumAllowances() {
		return numAllowances;
	}

	public void setNumAllowances(Integer numAllowances) {
		this.numAllowances = numAllowances;
	}

	public BigDecimal getAdditionalWh() {
		return additionalWh;
	}

	public void setAdditionalWh(BigDecimal additionalWh) {
		this.additionalWh = additionalWh;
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

	public Integer getIsSuiResState() {
		return isSuiResState;
	}

	public void setIsSuiResState(Integer isSuiResState) {
		this.isSuiResState = isSuiResState;
	}

	public Integer getIsSpecifySuiState() {
		return isSpecifySuiState;
	}

	public void setIsSpecifySuiState(Integer isSpecifySuiState) {
		this.isSpecifySuiState = isSpecifySuiState;
	}

	public String getSuiState() {
		return suiState;
	}

	public void setSuiState(String suiState) {
		this.suiState = suiState;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Integer getIsIrsStatusLock() {
		return isIrsStatusLock;
	}

	public void setIsIrsStatusLock(Integer isIrsStatusLock) {
		this.isIrsStatusLock = isIrsStatusLock;
	}

	public Integer getW4FedDeleted() {
		return w4FedDeleted;
	}

	public void setW4FedDeleted(Integer w4FedDeleted) {
		this.w4FedDeleted = w4FedDeleted;
	}

	public Integer getW4FedUpdateCount() {
		return w4FedUpdateCount;
	}

	public void setW4FedUpdateCount(Integer w4FedUpdateCount) {
		this.w4FedUpdateCount = w4FedUpdateCount;
	}

	public String getW4FedUserId() {
		return w4FedUserId;
	}

	public void setW4FedUserId(String w4FedUserId) {
		this.w4FedUserId = w4FedUserId;
	}

	public Date getW4FedUpdateDatetime() {
		return w4FedUpdateDatetime;
	}

	public void setW4FedUpdateDatetime(Date w4FedUpdateDatetime) {
		this.w4FedUpdateDatetime = w4FedUpdateDatetime;
	}

}