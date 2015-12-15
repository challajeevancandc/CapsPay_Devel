package com.capspay.dto.client;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ProjectDto implements Serializable {

	private static final long serialVersionUID = 7590142152229422617L;

	private Long projectId;
	private Long clientId;
	private Long trackingKeySetId;
	private Long reportGroupId;
	private Long clientProductionJobNumberId;
	private Long clientBillingContactId;
	private Long wcGroupId;
	private Long costGroupId;

	private String projectName;
	private String jobNumber;
	private String signatoryNumber;
	private String contactName;
	private String description;
	private String contactPhone;
	private String contactEmail;
	private String contractType;
	private String budget;
	private String projectCategory;
	private String projectSpecialRule;

	private String startOfProducersWeek;
	private String principalPhotoStartDate;

	private int isUseFrenchHours;
	private int isAllowWalkingMeals;
	private int isOptionToWaiveMP;
	private int isWaiveMP;
	private int isIgnorePremiumOT;
	private int isTravelAtOTpremiumRate;
	private int isForceZeroScale;

	private Long amJobNumber;
	private Long hireLocationId;
	private String workersCompensationTypeCode;
	private int isAllowPayBelowScale;
	private int isUseCostCodeMapping;
	
	private int departmentId;
	private String amDepartment;
	private String defaultWorkZone;
	private int isDefaulOnProd;

	private BigDecimal defaultTimeIn;
	private BigDecimal defaultTimeM1Out;
	private BigDecimal defaultTimeM1In;
	private BigDecimal defaultTimeOut;
	private String defaultTK1Value;
	private String defaultTK2Value;
	private String defaultTK3Value;
	private String defaultTK4Value;
	private String defaultTK5Value;
	private String defaultTK6Value;
	private String defaultTK7Value;
	private String defaultTK8Value;
	private String defaultTK9Value;
	private String defaultTK10Value;
	private int isAllowClientUse;
	private int isDefaultSUIOnResident;
	private int isDefaultWCOnResident;
	private int isNoBillingCutOffs;
	private int isSendCheckToClient;
	private String checkStubDetail;
	private int isEmailReportsToClient;
	private int isZipReports;
	private int isCalculateFlatPercent;
	private int isActive;
	private int isInternalUse;
	private int isSession;
	private int isCFWTExempt;
	private int isSickTimeAccrual;
	private String creditTerms;
	private Long diskFormatId;

	private int deleted;
	private int updateCount;
	private Date updateDatetime;
	private Long updateUser;
	
	private String projectUserId;
	private String userId;
	private String numberOfBatches;
	
	private Long projectLocationId1;
	private Long locationId1;
	private String locationState1;
	private String locationZip1;
	private String locationGeocode1;
	private String locationCountry1;
	private int projectLocationUpdateCount1;
	
	private Long projectLocationId2;
	private Long locationId2;
	private String locationState2;
	private String locationZip2;
	private String locationGeocode2;
	private String locationCountry2;
	private int projectLocationUpdateCount2;

	private Long projectLocationId3;
	private Long locationId3;
	private String locationState3;
	private String locationZip3;
	private String locationGeocode3;
	private String locationCountry3;
	private int projectLocationUpdateCount3;
	
	private Long projectLocationId4;
	private Long locationId4;
	private String locationState4;
	private String locationZip4;
	private String locationGeocode4;
	private String locationCountry4;
	private int projectLocationUpdateCount4;
	
	private String userIdPrefix;
	private String clientName;
	
	private String message;
	
	public Long getProjectId() {
		return projectId;
	}

	public void setProjectId(Long projectId) {
		this.projectId = projectId;
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public Long getTrackingKeySetId() {
		return trackingKeySetId;
	}

	public void setTrackingKeySetId(Long trackingKeySetId) {
		this.trackingKeySetId = trackingKeySetId;
	}

	public Long getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Long reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public Long getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Long clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
	}

	public Long getClientBillingContactId() {
		return clientBillingContactId;
	}

	public void setClientBillingContactId(Long clientBillingContactId) {
		this.clientBillingContactId = clientBillingContactId;
	}

	public Long getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Long wcGroupId) {
		this.wcGroupId = wcGroupId;
	}

	public Long getCostGroupId() {
		return costGroupId;
	}

	public void setCostGroupId(Long costGroupId) {
		this.costGroupId = costGroupId;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public String getJobNumber() {
		return jobNumber;
	}

	public void setJobNumber(String jobNumber) {
		this.jobNumber = jobNumber;
	}

	public String getSignatoryNumber() {
		return signatoryNumber;
	}

	public void setSignatoryNumber(String signatoryNumber) {
		this.signatoryNumber = signatoryNumber;
	}

	public String getContactName() {
		return contactName;
	}

	public void setContactName(String contactName) {
		this.contactName = contactName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getContactPhone() {
		return contactPhone;
	}

	public void setContactPhone(String contactPhone) {
		this.contactPhone = contactPhone;
	}

	public String getContactEmail() {
		return contactEmail;
	}

	public void setContactEmail(String contactEmail) {
		this.contactEmail = contactEmail;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

	public String getBudget() {
		return budget;
	}

	public void setBudget(String budget) {
		this.budget = budget;
	}

	public String getProjectCategory() {
		return projectCategory;
	}

	public void setProjectCategory(String projectCategory) {
		this.projectCategory = projectCategory;
	}

	public String getProjectSpecialRule() {
		return projectSpecialRule;
	}

	public void setProjectSpecialRule(String projectSpecialRule) {
		this.projectSpecialRule = projectSpecialRule;
	}

	public String getStartOfProducersWeek() {
		return startOfProducersWeek;
	}

	public void setStartOfProducersWeek(String startOfProducersWeek) {
		this.startOfProducersWeek = startOfProducersWeek;
	}

	public String getPrincipalPhotoStartDate() {
		return principalPhotoStartDate;
	}

	public void setPrincipalPhotoStartDate(String principalPhotoStartDate) {
		this.principalPhotoStartDate = principalPhotoStartDate;
	}

	public int getIsUseFrenchHours() {
		return isUseFrenchHours;
	}

	public void setIsUseFrenchHours(int isUseFrenchHours) {
		this.isUseFrenchHours = isUseFrenchHours;
	}

	public int getIsAllowWalkingMeals() {
		return isAllowWalkingMeals;
	}

	public void setIsAllowWalkingMeals(int isAllowWalkingMeals) {
		this.isAllowWalkingMeals = isAllowWalkingMeals;
	}

	public int getIsOptionToWaiveMP() {
		return isOptionToWaiveMP;
	}

	public void setIsOptionToWaiveMP(int isOptionToWaiveMP) {
		this.isOptionToWaiveMP = isOptionToWaiveMP;
	}

	public int getIsWaiveMP() {
		return isWaiveMP;
	}

	public void setIsWaiveMP(int isWaiveMP) {
		this.isWaiveMP = isWaiveMP;
	}

	public int getIsIgnorePremiumOT() {
		return isIgnorePremiumOT;
	}

	public void setIsIgnorePremiumOT(int isIgnorePremiumOT) {
		this.isIgnorePremiumOT = isIgnorePremiumOT;
	}

	public int getIsTravelAtOTpremiumRate() {
		return isTravelAtOTpremiumRate;
	}

	public void setIsTravelAtOTpremiumRate(int isTravelAtOTpremiumRate) {
		this.isTravelAtOTpremiumRate = isTravelAtOTpremiumRate;
	}

	public int getIsForceZeroScale() {
		return isForceZeroScale;
	}

	public void setIsForceZeroScale(int isForceZeroScale) {
		this.isForceZeroScale = isForceZeroScale;
	}

	public Long getAmJobNumber() {
		return amJobNumber;
	}

	public void setAmJobNumber(Long amJobNumber) {
		this.amJobNumber = amJobNumber;
	}

	public Long getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Long hireLocationId) {
		this.hireLocationId = hireLocationId;
	}

	public String getWorkersCompensationTypeCode() {
		return workersCompensationTypeCode;
	}

	public void setWorkersCompensationTypeCode(String workersCompensationTypeCode) {
		this.workersCompensationTypeCode = workersCompensationTypeCode;
	}

	public int getIsAllowPayBelowScale() {
		return isAllowPayBelowScale;
	}

	public void setIsAllowPayBelowScale(int isAllowPayBelowScale) {
		this.isAllowPayBelowScale = isAllowPayBelowScale;
	}

	public int getIsUseCostCodeMapping() {
		return isUseCostCodeMapping;
	}

	public void setIsUseCostCodeMapping(int isUseCostCodeMapping) {
		this.isUseCostCodeMapping = isUseCostCodeMapping;
	}

	public int getDepartmentId() {
	    return departmentId;
	}

	public void setDepartmentId(int departmentId) {
	    this.departmentId = departmentId;
	}

	public String getAmDepartment() {
		return amDepartment;
	}

	public void setAmDepartment(String amDepartment) {
		this.amDepartment = amDepartment;
	}

	public String getDefaultWorkZone() {
		return defaultWorkZone;
	}

	public void setDefaultWorkZone(String defaultWorkZone) {
		this.defaultWorkZone = defaultWorkZone;
	}

	public int getIsDefaulOnProd() {
		return isDefaulOnProd;
	}

	public void setIsDefaulOnProd(int isDefaulOnProd) {
		this.isDefaulOnProd = isDefaulOnProd;
	}

	public BigDecimal getDefaultTimeIn() {
		return defaultTimeIn;
	}

	public void setDefaultTimeIn(BigDecimal defaultTimeIn) {
		this.defaultTimeIn = defaultTimeIn;
	}

	public BigDecimal getDefaultTimeM1Out() {
		return defaultTimeM1Out;
	}

	public void setDefaultTimeM1Out(BigDecimal defaultTimeM1Out) {
		this.defaultTimeM1Out = defaultTimeM1Out;
	}

	public BigDecimal getDefaultTimeM1In() {
		return defaultTimeM1In;
	}

	public void setDefaultTimeM1In(BigDecimal defaultTimeM1In) {
		this.defaultTimeM1In = defaultTimeM1In;
	}

	public BigDecimal getDefaultTimeOut() {
		return defaultTimeOut;
	}

	public void setDefaultTimeOut(BigDecimal defaultTimeOut) {
		this.defaultTimeOut = defaultTimeOut;
	}

	public String getDefaultTK1Value() {
		return defaultTK1Value;
	}

	public void setDefaultTK1Value(String defaultTK1Value) {
		this.defaultTK1Value = defaultTK1Value;
	}

	public String getDefaultTK2Value() {
		return defaultTK2Value;
	}

	public void setDefaultTK2Value(String defaultTK2Value) {
		this.defaultTK2Value = defaultTK2Value;
	}

	public String getDefaultTK3Value() {
		return defaultTK3Value;
	}

	public void setDefaultTK3Value(String defaultTK3Value) {
		this.defaultTK3Value = defaultTK3Value;
	}

	public String getDefaultTK4Value() {
		return defaultTK4Value;
	}

	public void setDefaultTK4Value(String defaultTK4Value) {
		this.defaultTK4Value = defaultTK4Value;
	}

	public String getDefaultTK5Value() {
		return defaultTK5Value;
	}

	public void setDefaultTK5Value(String defaultTK5Value) {
		this.defaultTK5Value = defaultTK5Value;
	}

	public String getDefaultTK6Value() {
		return defaultTK6Value;
	}

	public void setDefaultTK6Value(String defaultTK6Value) {
		this.defaultTK6Value = defaultTK6Value;
	}

	public String getDefaultTK7Value() {
		return defaultTK7Value;
	}

	public void setDefaultTK7Value(String defaultTK7Value) {
		this.defaultTK7Value = defaultTK7Value;
	}

	public String getDefaultTK8Value() {
		return defaultTK8Value;
	}

	public void setDefaultTK8Value(String defaultTK8Value) {
		this.defaultTK8Value = defaultTK8Value;
	}

	public String getDefaultTK9Value() {
		return defaultTK9Value;
	}

	public void setDefaultTK9Value(String defaultTK9Value) {
		this.defaultTK9Value = defaultTK9Value;
	}

	public String getDefaultTK10Value() {
		return defaultTK10Value;
	}

	public void setDefaultTK10Value(String defaultTK10Value) {
		this.defaultTK10Value = defaultTK10Value;
	}

	public int getIsAllowClientUse() {
		return isAllowClientUse;
	}

	public void setIsAllowClientUse(int isAllowClientUse) {
		this.isAllowClientUse = isAllowClientUse;
	}

	public int getIsDefaultSUIOnResident() {
		return isDefaultSUIOnResident;
	}

	public void setIsDefaultSUIOnResident(int isDefaultSUIOnResident) {
		this.isDefaultSUIOnResident = isDefaultSUIOnResident;
	}

	public int getIsDefaultWCOnResident() {
		return isDefaultWCOnResident;
	}

	public void setIsDefaultWCOnResident(int isDefaultWCOnResident) {
		this.isDefaultWCOnResident = isDefaultWCOnResident;
	}

	public int getIsNoBillingCutOffs() {
		return isNoBillingCutOffs;
	}

	public void setIsNoBillingCutOffs(int isNoBillingCutOffs) {
		this.isNoBillingCutOffs = isNoBillingCutOffs;
	}

	public int getIsSendCheckToClient() {
		return isSendCheckToClient;
	}

	public void setIsSendCheckToClient(int isSendCheckToClient) {
		this.isSendCheckToClient = isSendCheckToClient;
	}

	public String getCheckStubDetail() {
		return checkStubDetail;
	}

	public void setCheckStubDetail(String checkStubDetail) {
		this.checkStubDetail = checkStubDetail;
	}

	public int getIsEmailReportsToClient() {
		return isEmailReportsToClient;
	}

	public void setIsEmailReportsToClient(int isEmailReportsToClient) {
		this.isEmailReportsToClient = isEmailReportsToClient;
	}

	public int getIsZipReports() {
		return isZipReports;
	}

	public void setIsZipReports(int isZipReports) {
		this.isZipReports = isZipReports;
	}

	public int getIsCalculateFlatPercent() {
		return isCalculateFlatPercent;
	}

	public void setIsCalculateFlatPercent(int isCalculateFlatPercent) {
		this.isCalculateFlatPercent = isCalculateFlatPercent;
	}

	public int getIsActive() {
		return isActive;
	}

	public void setIsActive(int isActive) {
		this.isActive = isActive;
	}

	public int getIsInternalUse() {
		return isInternalUse;
	}

	public void setIsInternalUse(int isInternalUse) {
		this.isInternalUse = isInternalUse;
	}

	public int getIsSession() {
		return isSession;
	}

	public void setIsSession(int isSession) {
		this.isSession = isSession;
	}

	public int getIsCFWTExempt() {
		return isCFWTExempt;
	}

	public void setIsCFWTExempt(int isCFWTExempt) {
		this.isCFWTExempt = isCFWTExempt;
	}

	public int getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(int isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public String getCreditTerms() {
		return creditTerms;
	}

	public void setCreditTerms(String creditTerms) {
		this.creditTerms = creditTerms;
	}

	public Long getDiskFormatId() {
		return diskFormatId;
	}

	public void setDiskFormatId(Long diskFormatId) {
		this.diskFormatId = diskFormatId;
	}

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public String getProjectUserId() {
		return projectUserId;
	}

	public void setProjectUserId(String projectUserId) {
		this.projectUserId = projectUserId;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getNumberOfBatches() {
	    return numberOfBatches;
	}

	public void setNumberOfBatches(String numberOfBatches) {
	    this.numberOfBatches = numberOfBatches;
	}

	public Long getProjectLocationId1() {
		return projectLocationId1;
	}

	public void setProjectLocationId1(Long projectLocationId1) {
		this.projectLocationId1 = projectLocationId1;
	}

	public Long getLocationId1() {
		return locationId1;
	}

	public void setLocationId1(Long locationId1) {
		this.locationId1 = locationId1;
	}

	public String getLocationState1() {
		return locationState1;
	}

	public void setLocationState1(String locationState1) {
		this.locationState1 = locationState1;
	}

	public String getLocationZip1() {
		return locationZip1;
	}

	public void setLocationZip1(String locationZip1) {
		this.locationZip1 = locationZip1;
	}

	public String getLocationGeocode1() {
		return locationGeocode1;
	}

	public void setLocationGeocode1(String locationGeocode1) {
		this.locationGeocode1 = locationGeocode1;
	}

	public Long getProjectLocationId2() {
		return projectLocationId2;
	}

	public void setProjectLocationId2(Long projectLocationId2) {
		this.projectLocationId2 = projectLocationId2;
	}

	public Long getLocationId2() {
		return locationId2;
	}

	public void setLocationId2(Long locationId2) {
		this.locationId2 = locationId2;
	}

	public String getLocationState2() {
		return locationState2;
	}

	public void setLocationState2(String locationState2) {
		this.locationState2 = locationState2;
	}

	public String getLocationZip2() {
		return locationZip2;
	}

	public void setLocationZip2(String locationZip2) {
		this.locationZip2 = locationZip2;
	}

	public String getLocationGeocode2() {
		return locationGeocode2;
	}

	public void setLocationGeocode2(String locationGeocode2) {
		this.locationGeocode2 = locationGeocode2;
	}

	public Long getProjectLocationId3() {
		return projectLocationId3;
	}

	public void setProjectLocationId3(Long projectLocationId3) {
		this.projectLocationId3 = projectLocationId3;
	}

	public Long getLocationId3() {
		return locationId3;
	}

	public void setLocationId3(Long locationId3) {
		this.locationId3 = locationId3;
	}

	public String getLocationState3() {
		return locationState3;
	}

	public void setLocationState3(String locationState3) {
		this.locationState3 = locationState3;
	}

	public String getLocationZip3() {
		return locationZip3;
	}

	public void setLocationZip3(String locationZip3) {
		this.locationZip3 = locationZip3;
	}

	public String getLocationGeocode3() {
		return locationGeocode3;
	}

	public void setLocationGeocode3(String locationGeocode3) {
		this.locationGeocode3 = locationGeocode3;
	}

	public Long getProjectLocationId4() {
		return projectLocationId4;
	}

	public void setProjectLocationId4(Long projectLocationId4) {
		this.projectLocationId4 = projectLocationId4;
	}

	public Long getLocationId4() {
		return locationId4;
	}

	public void setLocationId4(Long locationId4) {
		this.locationId4 = locationId4;
	}

	public String getLocationState4() {
		return locationState4;
	}

	public void setLocationState4(String locationState4) {
		this.locationState4 = locationState4;
	}

	public String getLocationZip4() {
		return locationZip4;
	}

	public void setLocationZip4(String locationZip4) {
		this.locationZip4 = locationZip4;
	}

	public String getLocationGeocode4() {
		return locationGeocode4;
	}

	public void setLocationGeocode4(String locationGeocode4) {
		this.locationGeocode4 = locationGeocode4;
	}

	public String getLocationCountry1() {
	    return locationCountry1;
	}

	public void setLocationCountry1(String locationCountry1) {
	    this.locationCountry1 = locationCountry1;
	}

	public String getLocationCountry2() {
	    return locationCountry2;
	}

	public void setLocationCountry2(String locationCountry2) {
	    this.locationCountry2 = locationCountry2;
	}

	public String getLocationCountry3() {
	    return locationCountry3;
	}

	public void setLocationCountry3(String locationCountry3) {
	    this.locationCountry3 = locationCountry3;
	}

	public String getLocationCountry4() {
	    return locationCountry4;
	}

	public void setLocationCountry4(String locationCountry4) {
	    this.locationCountry4 = locationCountry4;
	}

	public int getProjectLocationUpdateCount1() {
	    return projectLocationUpdateCount1;
	}

	public void setProjectLocationUpdateCount1(int projectLocationUpdateCount1) {
	    this.projectLocationUpdateCount1 = projectLocationUpdateCount1;
	}

	public int getProjectLocationUpdateCount2() {
	    return projectLocationUpdateCount2;
	}

	public void setProjectLocationUpdateCount2(int projectLocationUpdateCount2) {
	    this.projectLocationUpdateCount2 = projectLocationUpdateCount2;
	}

	public int getProjectLocationUpdateCount3() {
	    return projectLocationUpdateCount3;
	}

	public void setProjectLocationUpdateCount3(int projectLocationUpdateCount3) {
	    this.projectLocationUpdateCount3 = projectLocationUpdateCount3;
	}

	public int getProjectLocationUpdateCount4() {
	    return projectLocationUpdateCount4;
	}

	public void setProjectLocationUpdateCount4(int projectLocationUpdateCount4) {
	    this.projectLocationUpdateCount4 = projectLocationUpdateCount4;
	}

	public String getUserIdPrefix() {
		return userIdPrefix;
	}

	public void setUserIdPrefix(String userIdPrefix) {
		this.userIdPrefix = userIdPrefix;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

}
