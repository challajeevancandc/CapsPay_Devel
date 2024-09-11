package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import com.capspay.utils.ApplicationConstants;
import com.fasterxml.jackson.annotation.JsonFormat;

public class EorEmployeeDataDto implements Serializable {

	private static final long serialVersionUID = 7566433583258245470L;

	private Integer eorEmployeeId;
	private Integer eorEmployeeMasterId;
	private Integer eorId;
	private String ssn;
	private String alternateEmployeeID;
	private String employeeStatus = ApplicationConstants.EMPTY_STRING;
	private String termDate;
	private String lastName;
	private String firstName;
	private String middleInitial;
	private String gender;
	private String citizenStatus;
	private Integer employeeTypeId;
	private String employeeType = ApplicationConstants.EMPTY_STRING;
	private Integer eorEmployeeCorporationId;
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
	private String source;
	private String homeVenue;
	private String homeDivision;
	private String homeDepartment;
	private Integer clientId;
	private String clientName;
	private String clientHireDate;
	private String rehireDate;
	private String clientTermDate1;
	private String clientTermDate2;
	private Integer isSsnVerified;
	private Integer deleted;
	private Integer employeeDeleted;
	private Integer updateCount;
	private Integer employeeUpdateCount;
	private Integer updateUser;
	private String userId;
	private Date updateDatetime;
	private Integer clientEmployeeAlternateID;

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
	private Integer permanentAddressIsLatest;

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
	private Integer mailingAddressIsLatest;

	/* W4 Federal fields */
	private Long eorEmployeeW4FederalId;
	private String w4FederalFilingStatus;
	private Integer w4FederalNumAllowances;
	private BigDecimal w4FederalAdditionalWh;
	private Integer w4FederalIsFwtExempt;
	private String w4FederalExemptExpiry;
	private Integer w4FederalIsSuiResState;
	private Integer w4FederalIsSpecifySuiState;
	private String w4FederalSuiState;
	private String w4FederalEffectiveDate;
	private Integer w4FederalIsIrsStatusLock;
	private Integer w4FederalDeleted;
	private Integer w4FederalUpdateCount;
	private String w4FederalUserId;
	private Date w4FederalUpdateDatetime;
	private Integer w4FederalIsLatest;
	
	/* Current W4 Federal fields */
	private Long eorEmployeeCurrentW4FederalId;
	private String currentW4FederalFilingStatus;
	private BigDecimal currentW4FederalExtraWithholding;	
	private Integer currentW4FederalIsMultipleJobs;	
	private BigDecimal currentW4FederalDependentAmounts;
	private BigDecimal currentW4FederalOtherIncome;
	private BigDecimal currentW4FederalDeductions;	
	private Integer currentW4FederalIsFwtExempt;
	private String currentW4FederalExemptExpiry;	
	private Integer currentW4FederalIsSuiResState;
	private Integer currentW4FederalIsSpecifySuiState;
	private String currentW4FederalSuiState;
	private String currentW4FederalEffectiveDate;
	private Integer currentW4FederalIsIrsStatusLock;
	private Integer currentW4FederalDeleted;
	private Integer currentW4FederalUpdateCount;
	private String currentW4FederalUserId;
	private Date currentW4FederalUpdateDatetime;
	private Integer currentW4FederalIsLatest;
	private BigDecimal currentW4FederalJobPensionTotal;

	private EorEmployeeCorporationDto eorEmployeeCorporationDto;
	private String message;
	private boolean isNewEorEmployee = false;
	private Integer isEmployeePaid;
	
	private Integer isDirectDeposit = 0;
	private Integer isCompletedI9Received;
	
	private EorEmployeeEmergencyContactDto eorEmployeeEmergencyContactDto;
	private Integer projectId;
	private Integer isEmergencyContactFormEmpty;
	
	private Integer isW9Received;
	private Integer includeGTLIncomeInFIT;
	private Integer isEmployeeNewRegistration;
	private Integer isW9VerificationSuccess;
	private Integer isEmployeeExistInETC;
	private String 	corpType;
	@JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd")
	private String lastW9VerifiedDate;
	private Integer inactiveCorpEmployeeId;
	private Integer w2EmployeeId;
	private Integer inactiveEmployeeLOCorpId;
	private Integer paystubNotificationOptIn = 0;
	private Integer isPaperlessW2OptIn = 0;
	
	/* Letter of Indemnification (LOI) fields */
	private Integer isLOIReceived;
	private String isLOIReceivedDate;
	private String isLOIExpiryDate;
	private String loiUserId;
	private String loiUpdatedBy;
	//@JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss")
	private String loiUpdateDatetime;
	private int isFMSRequest = 0;
	private Integer isRetainMasterData;
	private String addressMessage = ApplicationConstants.EMPTY_STRING;
	private Integer isCurrentW4Federal;
	private Long lastPayrollInputId;
	private String corporationName;
	private String corporationType;
	private Integer corporationStatus;
	private String fedIdNumber;
	private String corpAddress1;
	private String corpAddress2;
	private String corpCity;
	private String corpState;
	private String corpZip;
	private String corpCountry;

	private Integer clientEmployeeId;
	private Integer isNonBinary;

	private Boolean isDataMigration = false;

	public Integer getIsEmergencyContactFormEmpty() {
		return isEmergencyContactFormEmpty;
	}

	public void setIsEmergencyContactFormEmpty(Integer isEmergencyContactFormEmpty) {
		this.isEmergencyContactFormEmpty = isEmergencyContactFormEmpty;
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

	public String getAlternateEmployeeID() {
		return alternateEmployeeID;
	}

	public void setAlternateEmployeeID(String alternateEmployeeID) {
		this.alternateEmployeeID = alternateEmployeeID;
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

	public Integer getEorEmployeeCorporationId() {
		return eorEmployeeCorporationId;
	}

	public void setEorEmployeeCorporationId(Integer eorEmployeeCorporationId) {
		this.eorEmployeeCorporationId = eorEmployeeCorporationId;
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
	
	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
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

	public String getClientTermDate1() {
		return clientTermDate1;
	}

	public void setClientTermDate1(String clientTermDate1) {
		this.clientTermDate1 = clientTermDate1;
	}

	public String getClientTermDate2() {
		return clientTermDate2;
	}

	public void setClientTermDate2(String clientTermDate2) {
		this.clientTermDate2 = clientTermDate2;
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

	public Integer getEmployeeDeleted() {
		return employeeDeleted;
	}

	public void setEmployeeDeleted(Integer employeeDeleted) {
		this.employeeDeleted = employeeDeleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getEmployeeUpdateCount() {
		return employeeUpdateCount;
	}

	public void setEmployeeUpdateCount(Integer employeeUpdateCount) {
		this.employeeUpdateCount = employeeUpdateCount;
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

	public Integer getClientEmployeeAlternateID() {
		return clientEmployeeAlternateID;
	}

	public void setClientEmployeeAlternateID(Integer clientEmployeeAlternateID) {
		this.clientEmployeeAlternateID = clientEmployeeAlternateID;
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

	

	public Long getEorEmployeeW4FederalId() {
		return eorEmployeeW4FederalId;
	}

	public void setEorEmployeeW4FederalId(Long eorEmployeeW4FederalId) {
		this.eorEmployeeW4FederalId = eorEmployeeW4FederalId;
	}

	public String getW4FederalFilingStatus() {
		return w4FederalFilingStatus;
	}

	public void setW4FederalFilingStatus(String w4FederalFilingStatus) {
		this.w4FederalFilingStatus = w4FederalFilingStatus;
	}

	public Integer getW4FederalNumAllowances() {
		return w4FederalNumAllowances;
	}

	public void setW4FederalNumAllowances(Integer w4FederalNumAllowances) {
		this.w4FederalNumAllowances = w4FederalNumAllowances;
	}

	public BigDecimal getW4FederalAdditionalWh() {
		return w4FederalAdditionalWh;
	}

	public void setW4FederalAdditionalWh(BigDecimal w4FederalAdditionalWh) {
		this.w4FederalAdditionalWh = w4FederalAdditionalWh;
	}

	public Integer getW4FederalIsFwtExempt() {
		return w4FederalIsFwtExempt;
	}

	public void setW4FederalIsFwtExempt(Integer w4FederalIsFwtExempt) {
		this.w4FederalIsFwtExempt = w4FederalIsFwtExempt;
	}

	public String getW4FederalExemptExpiry() {
		return w4FederalExemptExpiry;
	}

	public void setW4FederalExemptExpiry(String w4FederalExemptExpiry) {
		this.w4FederalExemptExpiry = w4FederalExemptExpiry;
	}

	public Integer getW4FederalIsSuiResState() {
		return w4FederalIsSuiResState;
	}

	public void setW4FederalIsSuiResState(Integer w4FederalIsSuiResState) {
		this.w4FederalIsSuiResState = w4FederalIsSuiResState;
	}

	public Integer getW4FederalIsSpecifySuiState() {
		return w4FederalIsSpecifySuiState;
	}

	public void setW4FederalIsSpecifySuiState(Integer w4FederalIsSpecifySuiState) {
		this.w4FederalIsSpecifySuiState = w4FederalIsSpecifySuiState;
	}

	public String getW4FederalSuiState() {
		return w4FederalSuiState;
	}

	public void setW4FederalSuiState(String w4FederalSuiState) {
		this.w4FederalSuiState = w4FederalSuiState;
	}

	public String getW4FederalEffectiveDate() {
		return w4FederalEffectiveDate;
	}

	public void setW4FederalEffectiveDate(String w4FederalEffectiveDate) {
		this.w4FederalEffectiveDate = w4FederalEffectiveDate;
	}

	public Integer getW4FederalIsIrsStatusLock() {
		return w4FederalIsIrsStatusLock;
	}

	public void setW4FederalIsIrsStatusLock(Integer w4FederalIsIrsStatusLock) {
		this.w4FederalIsIrsStatusLock = w4FederalIsIrsStatusLock;
	}

	public Integer getW4FederalDeleted() {
		return w4FederalDeleted;
	}

	public void setW4FederalDeleted(Integer w4FederalDeleted) {
		this.w4FederalDeleted = w4FederalDeleted;
	}

	public Integer getW4FederalUpdateCount() {
		return w4FederalUpdateCount;
	}

	public void setW4FederalUpdateCount(Integer w4FederalUpdateCount) {
		this.w4FederalUpdateCount = w4FederalUpdateCount;
	}

	public String getW4FederalUserId() {
		return w4FederalUserId;
	}

	public void setW4FederalUserId(String w4FederalUserId) {
		this.w4FederalUserId = w4FederalUserId;
	}

	public Date getW4FederalUpdateDatetime() {
		return w4FederalUpdateDatetime;
	}

	public void setW4FederalUpdateDatetime(Date w4FederalUpdateDatetime) {
		this.w4FederalUpdateDatetime = w4FederalUpdateDatetime;
	}

	public Integer getW4FederalIsLatest() {
		return w4FederalIsLatest;
	}

	public void setW4FederalIsLatest(Integer w4FederalIsLatest) {
		this.w4FederalIsLatest = w4FederalIsLatest;
	}

	public Long getEorEmployeeCurrentW4FederalId() {
		return eorEmployeeCurrentW4FederalId;
	}

	public void setEorEmployeeCurrentW4FederalId(Long eorEmployeeCurrentW4FederalId) {
		this.eorEmployeeCurrentW4FederalId = eorEmployeeCurrentW4FederalId;
	}

	public String getCurrentW4FederalFilingStatus() {
		return currentW4FederalFilingStatus;
	}

	public void setCurrentW4FederalFilingStatus(String currentW4FederalFilingStatus) {
		this.currentW4FederalFilingStatus = currentW4FederalFilingStatus;
	}

	public BigDecimal getCurrentW4FederalExtraWithholding() {
		return currentW4FederalExtraWithholding;
	}

	public void setCurrentW4FederalExtraWithholding(BigDecimal currentW4FederalExtraWithholding) {
		this.currentW4FederalExtraWithholding = currentW4FederalExtraWithholding;
	}

	public Integer getCurrentW4FederalIsMultipleJobs() {
		return currentW4FederalIsMultipleJobs;
	}

	public void setCurrentW4FederalIsMultipleJobs(Integer currentW4FederalIsMultipleJobs) {
		this.currentW4FederalIsMultipleJobs = currentW4FederalIsMultipleJobs;
	}

	public BigDecimal getCurrentW4FederalDependentAmounts() {
		return currentW4FederalDependentAmounts;
	}

	public void setCurrentW4FederalDependentAmounts(BigDecimal currentW4FederalDependentAmounts) {
		this.currentW4FederalDependentAmounts = currentW4FederalDependentAmounts;
	}

	public BigDecimal getCurrentW4FederalOtherIncome() {
		return currentW4FederalOtherIncome;
	}

	public void setCurrentW4FederalOtherIncome(BigDecimal currentW4FederalOtherIncome) {
		this.currentW4FederalOtherIncome = currentW4FederalOtherIncome;
	}

	public BigDecimal getCurrentW4FederalDeductions() {
		return currentW4FederalDeductions;
	}

	public void setCurrentW4FederalDeductions(BigDecimal currentW4FederalDeductions) {
		this.currentW4FederalDeductions = currentW4FederalDeductions;
	}

	public Integer getCurrentW4FederalIsFwtExempt() {
		return currentW4FederalIsFwtExempt;
	}

	public void setCurrentW4FederalIsFwtExempt(Integer currentW4FederalIsFwtExempt) {
		this.currentW4FederalIsFwtExempt = currentW4FederalIsFwtExempt;
	}

	public String getCurrentW4FederalExemptExpiry() {
		return currentW4FederalExemptExpiry;
	}

	public void setCurrentW4FederalExemptExpiry(String currentW4FederalExemptExpiry) {
		this.currentW4FederalExemptExpiry = currentW4FederalExemptExpiry;
	}

	public Integer getCurrentW4FederalIsSuiResState() {
		return currentW4FederalIsSuiResState;
	}

	public void setCurrentW4FederalIsSuiResState(Integer currentW4FederalIsSuiResState) {
		this.currentW4FederalIsSuiResState = currentW4FederalIsSuiResState;
	}

	public Integer getCurrentW4FederalIsSpecifySuiState() {
		return currentW4FederalIsSpecifySuiState;
	}

	public void setCurrentW4FederalIsSpecifySuiState(Integer currentW4FederalIsSpecifySuiState) {
		this.currentW4FederalIsSpecifySuiState = currentW4FederalIsSpecifySuiState;
	}

	public String getCurrentW4FederalSuiState() {
		return currentW4FederalSuiState;
	}

	public void setCurrentW4FederalSuiState(String currentW4FederalSuiState) {
		this.currentW4FederalSuiState = currentW4FederalSuiState;
	}

	public String getCurrentW4FederalEffectiveDate() {
		return currentW4FederalEffectiveDate;
	}

	public void setCurrentW4FederalEffectiveDate(String currentW4FederalEffectiveDate) {
		this.currentW4FederalEffectiveDate = currentW4FederalEffectiveDate;
	}

	public Integer getCurrentW4FederalIsIrsStatusLock() {
		return currentW4FederalIsIrsStatusLock;
	}

	public void setCurrentW4FederalIsIrsStatusLock(Integer currentW4FederalIsIrsStatusLock) {
		this.currentW4FederalIsIrsStatusLock = currentW4FederalIsIrsStatusLock;
	}

	public Integer getCurrentW4FederalDeleted() {
		return currentW4FederalDeleted;
	}

	public void setCurrentW4FederalDeleted(Integer currentW4FederalDeleted) {
		this.currentW4FederalDeleted = currentW4FederalDeleted;
	}

	public Integer getCurrentW4FederalUpdateCount() {
		return currentW4FederalUpdateCount;
	}

	public void setCurrentW4FederalUpdateCount(Integer currentW4FederalUpdateCount) {
		this.currentW4FederalUpdateCount = currentW4FederalUpdateCount;
	}

	public String getCurrentW4FederalUserId() {
		return currentW4FederalUserId;
	}

	public void setCurrentW4FederalUserId(String currentW4FederalUserId) {
		this.currentW4FederalUserId = currentW4FederalUserId;
	}

	public Date getCurrentW4FederalUpdateDatetime() {
		return currentW4FederalUpdateDatetime;
	}

	public void setCurrentW4FederalUpdateDatetime(Date currentW4FederalUpdateDatetime) {
		this.currentW4FederalUpdateDatetime = currentW4FederalUpdateDatetime;
	}

	public Integer getCurrentW4FederalIsLatest() {
		return currentW4FederalIsLatest;
	}

	public void setCurrentW4FederalIsLatest(Integer currentW4FederalIsLatest) {
		this.currentW4FederalIsLatest = currentW4FederalIsLatest;
	}

	public EorEmployeeCorporationDto getEorEmployeeCorporationDto() {
		return eorEmployeeCorporationDto;
	}

	public void setEorEmployeeCorporationDto(EorEmployeeCorporationDto eorEmployeeCorporationDto) {
		this.eorEmployeeCorporationDto = eorEmployeeCorporationDto;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public boolean isNewEorEmployee() {
		return isNewEorEmployee;
	}

	public void setNewEorEmployee(boolean isNewEorEmployee) {
		this.isNewEorEmployee = isNewEorEmployee;
	}

	public Integer getPermanentAddressIsLatest() {
		return permanentAddressIsLatest;
	}

	public void setPermanentAddressIsLatest(Integer permanentAddressIsLatest) {
		this.permanentAddressIsLatest = permanentAddressIsLatest;
	}

	public Integer getMailingAddressIsLatest() {
		return mailingAddressIsLatest;
	}

	public void setMailingAddressIsLatest(Integer mailingAddressIsLatest) {
		this.mailingAddressIsLatest = mailingAddressIsLatest;
	}

	public Integer getIsDirectDeposit() {
		return isDirectDeposit;
	}

	public void setIsDirectDeposit(Integer isDirectDeposit) {
		this.isDirectDeposit = isDirectDeposit;
	}

	public Integer getIsEmployeePaid() {
		return isEmployeePaid;
	}

	public void setIsEmployeePaid(Integer isEmployeePaid) {
		this.isEmployeePaid = isEmployeePaid;
	}

	public Integer getIsCompletedI9Received() {
		return isCompletedI9Received;
	}

	public void setIsCompletedI9Received(Integer isCompletedI9Received) {
		this.isCompletedI9Received = isCompletedI9Received;
	}

	public EorEmployeeEmergencyContactDto getEorEmployeeEmergencyContactDto() {
		return eorEmployeeEmergencyContactDto;
	}

	public void setEorEmployeeEmergencyContactDto(EorEmployeeEmergencyContactDto eorEmployeeEmergencyContactDto) {
		this.eorEmployeeEmergencyContactDto = eorEmployeeEmergencyContactDto;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getIsW9Received() {
		return isW9Received;
	}

	public void setIsW9Received(Integer isW9Received) {
		this.isW9Received = isW9Received;
	}

	public Integer getIncludeGTLIncomeInFIT() {
		return includeGTLIncomeInFIT;
	}

	public void setIncludeGTLIncomeInFIT(Integer includeGTLIncomeInFIT) {
		this.includeGTLIncomeInFIT = includeGTLIncomeInFIT;
	}

	public Integer getIsEmployeeNewRegistration() {
		return isEmployeeNewRegistration;
	}

	public void setIsEmployeeNewRegistration(Integer isEmployeeNewRegistration) {
		this.isEmployeeNewRegistration = isEmployeeNewRegistration;
	}

	public Integer getIsW9VerificationSuccess() {
		return isW9VerificationSuccess;
	}

	public void setIsW9VerificationSuccess(Integer isW9VerificationSuccess) {
		this.isW9VerificationSuccess = isW9VerificationSuccess;
	}

	public String getCorpType() {
		return corpType;
	}

	public void setCorpType(String corpType) {
		this.corpType = corpType;
	}

	public Integer getIsEmployeeExistInETC() {
		return isEmployeeExistInETC;
	}

	public void setIsEmployeeExistInETC(Integer isEmployeeExistInETC) {
		this.isEmployeeExistInETC = isEmployeeExistInETC;
	}
	
	public Integer getInactiveCorpEmployeeId() {
		return inactiveCorpEmployeeId;
	}

	public void setInactiveCorpEmployeeId(Integer inactiveCorpEmployeeId) {
		this.inactiveCorpEmployeeId = inactiveCorpEmployeeId;
	}

	public Integer getW2EmployeeId() {
		return w2EmployeeId;
	}

	public void setW2EmployeeId(Integer w2EmployeeId) {
		this.w2EmployeeId = w2EmployeeId;
	}

	public Integer getInactiveEmployeeLOCorpId() {
		return inactiveEmployeeLOCorpId;
	}

	public void setInactiveEmployeeLOCorpId(Integer inactiveEmployeeLOCorpId) {
		this.inactiveEmployeeLOCorpId = inactiveEmployeeLOCorpId;
	}

	public String getLastW9VerifiedDate() {
		return lastW9VerifiedDate;
	}

	public void setLastW9VerifiedDate(String lastW9VerifiedDate) {
		this.lastW9VerifiedDate = lastW9VerifiedDate;
	}

	public Integer getPaystubNotificationOptIn() {
		return paystubNotificationOptIn;
	}

	public void setPaystubNotificationOptIn(Integer paystubNotificationOptIn) {
		this.paystubNotificationOptIn = paystubNotificationOptIn;
	}

	public BigDecimal getCurrentW4FederalJobPensionTotal() {
		return currentW4FederalJobPensionTotal;
	}

	public void setCurrentW4FederalJobPensionTotal(BigDecimal currentW4FederalJobPensionTotal) {
		this.currentW4FederalJobPensionTotal = currentW4FederalJobPensionTotal;
	}

	public Integer getIsLOIReceived() {
		return isLOIReceived;
	}

	public void setIsLOIReceived(Integer isLOIReceived) {
		this.isLOIReceived = isLOIReceived;
	}

	public String getIsLOIReceivedDate() {
		return isLOIReceivedDate;
	}

	public void setIsLOIReceivedDate(String isLOIReceivedDate) {
		this.isLOIReceivedDate = isLOIReceivedDate;
	}

	public String getIsLOIExpiryDate() {
		return isLOIExpiryDate;
	}

	public void setIsLOIExpiryDate(String isLOIExpiryDate) {
		this.isLOIExpiryDate = isLOIExpiryDate;
	}

	public String getLoiUserId() {
		return loiUserId;
	}

	public void setLoiUserId(String loiUserId) {
		this.loiUserId = loiUserId;
	}
		
	public String getLoiUpdateDatetime() {
		return loiUpdateDatetime;
	}

	public void setLoiUpdateDatetime(String loiUpdateDatetime) {
		this.loiUpdateDatetime = loiUpdateDatetime;
	}

	public String getLoiUpdatedBy() {
		return loiUpdatedBy;
	}

	public void setLoiUpdatedBy(String loiUpdatedBy) {
		this.loiUpdatedBy = loiUpdatedBy;
	}

	public Integer getIsPaperlessW2OptIn() {
		return isPaperlessW2OptIn;
	}

	public void setIsPaperlessW2OptIn(Integer isPaperlessW2OptIn) {
		this.isPaperlessW2OptIn = isPaperlessW2OptIn;
	}

	public int getIsFMSRequest() {
		return isFMSRequest;
	}

	public void setIsFMSRequest(int isFMSRequest) {
		this.isFMSRequest = isFMSRequest;
	}

	public Integer getIsRetainMasterData() {
		return isRetainMasterData;
	}

	public void setIsRetainMasterData(Integer isRetainMasterData) {
		this.isRetainMasterData = isRetainMasterData;
	}

	public String getAddressMessage() {
		return addressMessage;
	}

	public void setAddressMessage(String addressMessage) {
		this.addressMessage = addressMessage;
	}

	public Integer getIsCurrentW4Federal() {
		return isCurrentW4Federal;
	}

	public void setIsCurrentW4Federal(Integer isCurrentW4Federal) {
		this.isCurrentW4Federal = isCurrentW4Federal;
	}

	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}

	public String getCorporationName() {
		return corporationName;
	}

	public void setCorporationName(String corporationName) {
		this.corporationName = corporationName;
	}

	public Integer getCorporationStatus() {
		return corporationStatus;
	}

	public void setCorporationStatus(Integer corporationStatus) {
		this.corporationStatus = corporationStatus;
	}

	public String getFedIdNumber() {
		return fedIdNumber;
	}

	public void setFedIdNumber(String fedIdNumber) {
		this.fedIdNumber = fedIdNumber;
	}

	public String getCorpAddress1() {
		return corpAddress1;
	}

	public void setCorpAddress1(String corpAddress1) {
		this.corpAddress1 = corpAddress1;
	}

	public String getCorpAddress2() {
		return corpAddress2;
	}

	public void setCorpAddress2(String corpAddress2) {
		this.corpAddress2 = corpAddress2;
	}

	public String getCorpCity() {
		return corpCity;
	}

	public void setCorpCity(String corpCity) {
		this.corpCity = corpCity;
	}

	public String getCorpState() {
		return corpState;
	}

	public void setCorpState(String corpState) {
		this.corpState = corpState;
	}

	public String getCorpZip() {
		return corpZip;
	}

	public void setCorpZip(String corpZip) {
		this.corpZip = corpZip;
	}

	public String getCorpCountry() {
		return corpCountry;
	}

	public void setCorpCountry(String corpCountry) {
		this.corpCountry = corpCountry;
	}

	public String getCorporationType() {
		return corporationType;
	}

	public void setCorporationType(String corporationType) {
		this.corporationType = corporationType;
	}

	public Integer getClientEmployeeId() {
		return clientEmployeeId;
	}

	public void setClientEmployeeId(Integer clientEmployeeId) {
		this.clientEmployeeId = clientEmployeeId;
	}

	public Integer getIsNonBinary() {
		return isNonBinary;
	}

	public void setIsNonBinary(Integer isNonBinary) {
		this.isNonBinary = isNonBinary;
	}

	public Boolean getIsDataMigration() {
		return isDataMigration;
	}

	public void setIsDataMigration(Boolean isDataMigration) {
		this.isDataMigration = isDataMigration;
	}
}