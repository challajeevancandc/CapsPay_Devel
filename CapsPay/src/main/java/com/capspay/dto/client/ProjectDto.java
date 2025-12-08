package com.capspay.dto.client;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;

import com.capspay.dto.projects.CoordinatorDto;
import com.capspay.dto.projects.LocationDto;

public class ProjectDto implements Serializable {

	private static final long serialVersionUID = 7590142152229422617L;

	private Integer projectId;
	private Integer clientId;
	private Integer trackingKeySetId;
	private Integer reportGroupId;
	private Integer clientProductionJobNumberId;
	private Integer clientBillingContactId;
	private Integer wcGroupId;
	private Integer costGroupId;
	private boolean isDuplicateJobNumber;

	private String projectName;
	private String jobNumber;
	private String signatoryNumber;
	private String contactName;
	private String description;
	private String contactPhone;
	private String contactEmail;
	private String contractType;
	private Integer contractTypeId;
	private String budget;
	private Integer budgetTypeId;
	private String projectCategory;
	private Integer projectCategoryId;
	private String projectSpecialRule;
	private Integer projectSpecialRuleId;

	private String startOfProducersWeek;
	private String principalPhotoStartDate;

	private int isUseFrenchHours;
	private int isAllowWalkingMeals;
	private int isOptionToWaiveMP;
	private int isWaiveMP;
	private int isIgnorePremiumOT;
	private int isTravelAtOTpremiumRate;
	private int isForceZeroScale;

	private Integer amJobNumber;
	private Integer hireLocationId;
	private String workersCompensationTypeCode;
	private int isAllowPayBelowScale;
	private int isUseCostCodeMapping;

	private Integer departmentId;
	private String amDepartment;
	private String defaultWorkZone;
	private Integer isDefaultOnProd;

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
	private Integer diskFormatId;
	private Integer productLineId;

	private int deleted;
	private int updateCount;
	private String updateDatetime;
	private Integer updateUser;

	private String projectUserId;
	private String userId;
	private String numberOfBatches;

	private Integer projectLocationId1;
	private Integer locationId1;
	private String locationState1;
	private String locationZip1;
	private String locationGeocode1;
	private String locationCountry1;
	private int projectLocationUpdateCount1;
	private int isLatestProjectLocation1 = 0;

	private Integer projectLocationId2;
	private Integer locationId2;
	private String locationState2;
	private String locationZip2;
	private String locationGeocode2;
	private String locationCountry2;
	private int projectLocationUpdateCount2;
	private int isLatestProjectLocation2 = 0;

	private Integer projectLocationId3;
	private Integer locationId3;
	private String locationState3;
	private String locationZip3;
	private String locationGeocode3;
	private String locationCountry3;
	private int projectLocationUpdateCount3;
	private int isLatestProjectLocation3 = 0;

	private Integer projectLocationId4;
	private Integer locationId4;
	private String locationState4;
	private String locationZip4;
	private String locationGeocode4;
	private String locationCountry4;
	private int projectLocationUpdateCount4;
	private int isLatestProjectLocation4 = 0;

	private String userIdPrefix;
	private String clientName;
	private Integer isExternalUser;
	private Integer garnishmentWorkWeek;
	private Integer isPL1InUse;
	private Integer isPL2InUse;
	private Integer isPL3InUse;
	private Integer isPL4InUse;

	private Integer isAllowSpecialCharacterTKValues;
	private String ccProjectNumber;
	private String message;
	private Integer offsetRecordCount;
	private String payFrequency;
	private Integer extrasProjectTypeId;
	private Integer projectOrgId;
	private int isLatestContractType = 0;
	private String prevContractType;
	private Integer prevContractTypeId;
	private Boolean isAdmin;
	private Integer isTaxIncentiveProject;
	private Integer isExcludeFromWCompValidation;
	private Integer isOnboardedToStudioPlus;
	private Integer isWhiteListedInIPCP;
	private Integer ipcpAssessmentType;
	private Integer isFMSRequest=0;
	private String source;
	private Long lastPayrollInputId;
	
	private List<CoordinatorDto> projectCoordinatorList;
	private List<LocationDto> projectLocationList;
	private Integer eorId;
	private String  estimatedWrapDate;

	private Integer isUseNondiscretionaryPaycodes=1;
	
	private Integer tenantId;

	private boolean isUpdateFMSOrg;

	private Boolean isDataMigration = false;

	private Integer isPaySheetPerTimecard;

	private String  startDate;

	private String  projectEndDate;

	private int isUpdateTimecardsTaxFrequency = 0;

	private Integer isStandardTime;

	private Integer is111LineProducerOtApproved;

	private Integer is111MpApproved;
	public Integer getProjectId() {
		return projectId;
	}

	public Integer getExtrasProjectTypeId() {
		return extrasProjectTypeId;
	}

	public void setExtrasProjectTypeId(Integer extrasProjectTypeId) {
		this.extrasProjectTypeId = extrasProjectTypeId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getTrackingKeySetId() {
		return trackingKeySetId;
	}

	public void setTrackingKeySetId(Integer trackingKeySetId) {
		this.trackingKeySetId = trackingKeySetId;
	}

	public Integer getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Integer reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public Integer getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
	}

	public Integer getClientBillingContactId() {
		return clientBillingContactId;
	}

	public void setClientBillingContactId(Integer clientBillingContactId) {
		this.clientBillingContactId = clientBillingContactId;
	}

	public Integer getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Integer wcGroupId) {
		this.wcGroupId = wcGroupId;
	}

	public Integer getCostGroupId() {
		return costGroupId;
	}

	public void setCostGroupId(Integer costGroupId) {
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

	public Integer getContractTypeId() {
		return contractTypeId;
	}

	public void setContractTypeId(Integer contractTypeId) {
		this.contractTypeId = contractTypeId;
	}

	public String getBudget() {
		return budget;
	}

	public void setBudget(String budget) {
		this.budget = budget;
	}

	public Integer getBudgetTypeId() {
		return budgetTypeId;
	}

	public void setBudgetTypeId(Integer budgetTypeId) {
		this.budgetTypeId = budgetTypeId;
	}

	public String getProjectCategory() {
		return projectCategory;
	}

	public void setProjectCategory(String projectCategory) {
		this.projectCategory = projectCategory;
	}

	public Integer getProjectCategoryId() {
		return projectCategoryId;
	}

	public void setProjectCategoryId(Integer projectCategoryId) {
		this.projectCategoryId = projectCategoryId;
	}

	public String getProjectSpecialRule() {
		return projectSpecialRule;
	}

	public void setProjectSpecialRule(String projectSpecialRule) {
		this.projectSpecialRule = projectSpecialRule;
	}

	public Integer getProjectSpecialRuleId() {
		return projectSpecialRuleId;
	}

	public void setProjectSpecialRuleId(Integer projectSpecialRuleId) {
		this.projectSpecialRuleId = projectSpecialRuleId;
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

	public Integer getAmJobNumber() {
		return amJobNumber;
	}

	public void setAmJobNumber(Integer amJobNumber) {
		this.amJobNumber = amJobNumber;
	}

	public Integer getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Integer hireLocationId) {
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

	public Integer getDepartmentId() {
		return departmentId;
	}

	public void setDepartmentId(Integer departmentId) {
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

	public Integer getIsDefaultOnProd() {
		return isDefaultOnProd;
	}

	public void setIsDefaultOnProd(Integer isDefaultOnProd) {
		this.isDefaultOnProd = isDefaultOnProd;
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

	public Integer getDiskFormatId() {
		return diskFormatId;
	}

	public void setDiskFormatId(Integer diskFormatId) {
		this.diskFormatId = diskFormatId;
	}

	public Integer getProductLineId() {
		return productLineId;
	}

	public void setProductLineId(Integer productLineId) {
		this.productLineId = productLineId;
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

	public String getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(String updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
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

	public Integer getProjectLocationId1() {
		return projectLocationId1;
	}

	public void setProjectLocationId1(Integer projectLocationId1) {
		this.projectLocationId1 = projectLocationId1;
	}

	public Integer getLocationId1() {
		return locationId1;
	}

	public void setLocationId1(Integer locationId1) {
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

	public Integer getProjectLocationId2() {
		return projectLocationId2;
	}

	public void setProjectLocationId2(Integer projectLocationId2) {
		this.projectLocationId2 = projectLocationId2;
	}

	public Integer getLocationId2() {
		return locationId2;
	}

	public void setLocationId2(Integer locationId2) {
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

	public Integer getProjectLocationId3() {
		return projectLocationId3;
	}

	public void setProjectLocationId3(Integer projectLocationId3) {
		this.projectLocationId3 = projectLocationId3;
	}

	public Integer getLocationId3() {
		return locationId3;
	}

	public void setLocationId3(Integer locationId3) {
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

	public Integer getProjectLocationId4() {
		return projectLocationId4;
	}

	public void setProjectLocationId4(Integer projectLocationId4) {
		this.projectLocationId4 = projectLocationId4;
	}

	public Integer getLocationId4() {
		return locationId4;
	}

	public void setLocationId4(Integer locationId4) {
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

	public int getIsLatestProjectLocation1() {
		return isLatestProjectLocation1;
	}

	public void setIsLatestProjectLocation1(int isLatestProjectLocation1) {
		this.isLatestProjectLocation1 = isLatestProjectLocation1;
	}

	public int getIsLatestProjectLocation2() {
		return isLatestProjectLocation2;
	}

	public void setIsLatestProjectLocation2(int isLatestProjectLocation2) {
		this.isLatestProjectLocation2 = isLatestProjectLocation2;
	}

	public int getIsLatestProjectLocation3() {
		return isLatestProjectLocation3;
	}

	public void setIsLatestProjectLocation3(int isLatestProjectLocation3) {
		this.isLatestProjectLocation3 = isLatestProjectLocation3;
	}

	public int getIsLatestProjectLocation4() {
		return isLatestProjectLocation4;
	}

	public void setIsLatestProjectLocation4(int isLatestProjectLocation4) {
		this.isLatestProjectLocation4 = isLatestProjectLocation4;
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

	public Integer getIsExternalUser() {
		return isExternalUser;
	}

	public void setIsExternalUser(Integer isExternalUser) {
		this.isExternalUser = isExternalUser;
	}

	public Integer getGarnishmentWorkWeek() {
		return garnishmentWorkWeek;
	}

	public void setGarnishmentWorkWeek(Integer garnishmentWorkWeek) {
		this.garnishmentWorkWeek = garnishmentWorkWeek;
	}

	public Integer getIsPL1InUse() {
		return isPL1InUse;
	}

	public void setIsPL1InUse(Integer isPL1InUse) {
		this.isPL1InUse = isPL1InUse;
	}

	public Integer getIsPL2InUse() {
		return isPL2InUse;
	}

	public void setIsPL2InUse(Integer isPL2InUse) {
		this.isPL2InUse = isPL2InUse;
	}

	public Integer getIsPL3InUse() {
		return isPL3InUse;
	}

	public void setIsPL3InUse(Integer isPL3InUse) {
		this.isPL3InUse = isPL3InUse;
	}

	public Integer getIsPL4InUse() {
		return isPL4InUse;
	}

	public void setIsPL4InUse(Integer isPL4InUse) {
		this.isPL4InUse = isPL4InUse;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public boolean isDuplicateJobNumber() {
		return isDuplicateJobNumber;
	}

	public void setDuplicateJobNumber(boolean isDuplicateJobNumber) {
		this.isDuplicateJobNumber = isDuplicateJobNumber;
	}

	public Integer getOffsetRecordCount() {
		return offsetRecordCount;
	}

	public void setOffsetRecordCount(Integer offsetRecordCount) {
		this.offsetRecordCount = offsetRecordCount;
	}

	public Integer getIsAllowSpecialCharacterTKValues() {
		return isAllowSpecialCharacterTKValues;
	}

	public void setIsAllowSpecialCharacterTKValues(Integer isAllowSpecialCharacterTKValues) {
		this.isAllowSpecialCharacterTKValues = isAllowSpecialCharacterTKValues;
	}

	public String getCcProjectNumber() {
		return ccProjectNumber;
	}

	public void setCcProjectNumber(String ccProjectNumber) {
		this.ccProjectNumber = ccProjectNumber;
	}

	public String getPayFrequency() {
		return payFrequency;
	}

	public void setPayFrequency(String payFrequency) {
		this.payFrequency = payFrequency;
	}

	public Integer getProjectOrgId() {
		return projectOrgId;
	}

	public void setProjectOrgId(Integer projectOrgId) {
		this.projectOrgId = projectOrgId;
	}

	public int getIsLatestContractType() {
		return isLatestContractType;
	}

	public void setIsLatestContractType(int isLatestContractType) {
		this.isLatestContractType = isLatestContractType;
	}

	public String getPrevContractType() {
		return prevContractType;
	}

	public void setPrevContractType(String prevContractType) {
		this.prevContractType = prevContractType;
	}

	public Integer getPrevContractTypeId() {
		return prevContractTypeId;
	}

	public void setPrevContractTypeId(Integer prevContractTypeId) {
		this.prevContractTypeId = prevContractTypeId;
	}

	public Boolean getIsAdmin() {
		return isAdmin;
	}

	public void setIsAdmin(Boolean isAdmin) {
		this.isAdmin = isAdmin;
	}

	public Integer getIsTaxIncentiveProject() {
		return isTaxIncentiveProject;
	}

	public void setIsTaxIncentiveProject(Integer isTaxIncentiveProject) {
		this.isTaxIncentiveProject = isTaxIncentiveProject;
	}

	public Integer getIsExcludeFromWCompValidation() {
		return isExcludeFromWCompValidation;
	}

	public void setIsExcludeFromWCompValidation(Integer isExcludeFromWCompValidation) {
		this.isExcludeFromWCompValidation = isExcludeFromWCompValidation;
	}

	public Integer getIsOnboardedToStudioPlus() {
		return isOnboardedToStudioPlus;
	}

	public void setIsOnboardedToStudioPlus(Integer isOnboardedToStudioPlus) {
		this.isOnboardedToStudioPlus = isOnboardedToStudioPlus;
	}

	public Integer getIsWhiteListedInIPCP() {
		return isWhiteListedInIPCP;
	}

	public void setIsWhiteListedInIPCP(Integer isWhiteListedInIPCP) {
		this.isWhiteListedInIPCP = isWhiteListedInIPCP;
	}

	public Integer getIpcpAssessmentType() {
		return ipcpAssessmentType;
	}

	public void setIpcpAssessmentType(Integer ipcpAssessmentType) {
		this.ipcpAssessmentType = ipcpAssessmentType;
	}


	public Integer getIsFMSRequest() {
		return isFMSRequest;
	}

	public void setIsFMSRequest(Integer isFMSRequest) {
		this.isFMSRequest = isFMSRequest;
	}

	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
	}

	public List<CoordinatorDto> getProjectCoordinatorList() {
		return projectCoordinatorList;
	}

	public void setProjectCoordinatorList(List<CoordinatorDto> projectCoordinatorList) {
		this.projectCoordinatorList = projectCoordinatorList;
	}

	public List<LocationDto> getProjectLocationList() {
		return projectLocationList;
	}

	public void setProjectLocationList(List<LocationDto> projectLocationList) {
		this.projectLocationList = projectLocationList;
	}
	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}
	

	public Integer getIsUseNondiscretionaryPaycodes() {
		return isUseNondiscretionaryPaycodes;
	}

	public void setIsUseNondiscretionaryPaycodes(Integer isUseNondiscretionaryPaycodes) {
		this.isUseNondiscretionaryPaycodes = isUseNondiscretionaryPaycodes;
	}

	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}

	public String getEstimatedWrapDate() {
		return estimatedWrapDate;
	}

	public void setEstimatedWrapDate(String estimatedWrapDate) {
		this.estimatedWrapDate = estimatedWrapDate;
	}

	public Integer getTenantId() {
		return tenantId;
	}

	public void setTenantId(Integer tenantId) {
		this.tenantId = tenantId;
	}

	public boolean getIsUpdateFMSOrg() {
		return isUpdateFMSOrg;
	}

	public void setIsUpdateFMSOrg(boolean isUpdateFMSOrg) {
		this.isUpdateFMSOrg = isUpdateFMSOrg;
		}

	public Boolean getIsDataMigration() {
		return isDataMigration;
	}

	public void setIsDataMigration(Boolean isDataMigration) {
		this.isDataMigration = isDataMigration;
	}

	public Integer getIsPaySheetPerTimecard() {
		return isPaySheetPerTimecard;
	}

	public void setIsPaySheetPerTimecard(Integer isPaySheetPerTimecard) {
		this.isPaySheetPerTimecard = isPaySheetPerTimecard;
	}

	public String getStartDate() {
		return startDate;
	}

	public void setStartDate(String startDate) {
		this.startDate = startDate;
	}

	public String getProjectEndDate() {
		return projectEndDate;
	}

	public void setProjectEndDate(String projectEndDate) {
		this.projectEndDate = projectEndDate;
	}

	public int getIsUpdateTimecardsTaxFrequency() {
		return isUpdateTimecardsTaxFrequency;
	}

	public void setIsUpdateTimecardsTaxFrequency(int isUpdateTimecardsTaxFrequency) {
		this.isUpdateTimecardsTaxFrequency = isUpdateTimecardsTaxFrequency;
	}

	public Integer getIsStandardTime() {
		return isStandardTime;
	}

	public void setIsStandardTime(Integer isStandardTime) {
		this.isStandardTime = isStandardTime;
	}

	public Integer getIs111LineProducerOtApproved() {
		return is111LineProducerOtApproved;
	}

	public void setIs111LineProducerOtApproved(Integer is111LineProducerOtApproved) {
		this.is111LineProducerOtApproved = is111LineProducerOtApproved;
	}

	public Integer getIs111MpApproved() {
		return is111MpApproved;
	}

	public void setIs111MpApproved(Integer is111MpApproved) {
		this.is111MpApproved = is111MpApproved;
	}
}
