package com.capspay.dto.combo;

import java.io.Serializable;
import java.math.BigDecimal;

public class ProjectHeaderComboDto implements Serializable {

	private static final long serialVersionUID = 8969082386938297837L;

	private Integer projectId;
	private String projectName;
	private Integer trackingKeySetId;
	private String contractType;
	private String description;
	private Integer budgetTypeId; //
	private Integer isAllowWalkingMeals;
	private Integer isWaiveMP;
	private Integer isNoBillingCutOffs;
	private Integer isEmailReportsToClient;
	private Integer isZipReports = 0;
	private Integer isSendCheckToClient;
	private String checkStubDetail;
	private Integer isOptionToWaiveMP;
	private String jobNumber;
	private Integer isUseFrenchHours;
	private Integer isIgnorePremiumOT;
	private Integer isForceZeroScale; 
	private Integer isCfwtExempt;
	private Integer isActive;
	private Integer isCFWTExempt;
	private String contactName;
	private String contactEmail;
	private String contactPhone;
	private String startOfProducersWeek;
	private String amJobNumber;
	private Integer clientId;
	private Long hireLocationId;
	private String workersCompensationTypeCode;
	private Integer isAllowPayBelowScale;
	private Integer departmentId;
	private String amDepartment;
	private String defaultWorkZone;
	private Integer isDefaulOnProd;
	private BigDecimal defaultTimeIn;
	private BigDecimal defaultTimeM1Out;
	private BigDecimal defaultTimeM1In;
	private BigDecimal defaultTimeOut;
	private String defaultTK1Value;
	private String defaultTK2Value;
	private String defaultTK3Value;
	private String defaultTK4Value;
	private String defaultTK5Value;
	private String tk1Name;
	private Integer tk1Allow;
	private Integer tk1Req;
	private String tk2Name;
	private Integer tk2Allow;
	private Integer tk2Req;
	private String tk3Name;
	private Integer tk3Allow;
	private Integer tk3Req;
	private String tk4Name;
	private Integer tk4Allow;
	private Integer tk4Req;
	private String tk5Name;
	private Integer tk5Allow;
	private Integer tk5Req;
	private String tk6Name;
	private Integer tk6Allow;
	private Integer tk6Req;
	private String tk7Name;
	private Integer tk7Allow;
	private Integer tk7Req;
	private String tk8Name;
	private Integer tk8Allow;
	private Integer tk8Req;
	private String tk9Name;
	private Integer tk9Allow;
	private Integer tk9Req;
	private String tk10Name;
	private Integer tk10Allow;
	private Integer tk10Req;
	private String projectCategory;
	private String projectSpecialRule;
	private String projectUserId;
	private String locationId;
	private Integer projectLocationId;
	private Integer isUseCostCodeMapping;
	private Integer isTravelAtOTpremiumRate;
	private String userId;
	private Integer deleted;
	private String updateDatetime;
	private Integer updateCount;
	private Long reportGroupId;
	private Integer contractTypeId;
	private Integer projectSpecialRuleId;
	private Integer projectCategoryId;
	private Integer clientProductionJobNumberId;
	private String signatoryNumber;
	private String reportGroupName;
	private Integer isAllowSpecialCharacterTKValues;
	private Integer extrasProjectTypeId;
	private Integer isTaxIncentiveProject;
	private Integer isOnboardedToStudioPlus;
	private Integer isWhiteListedForVerification;

	private Integer isPaySheetPerTimecard;

	private String  startDate;

	private String estimatedWrapDate;
	
	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getIsAllowWalkingMeals() {
		return isAllowWalkingMeals;
	}

	public void setIsAllowWalkingMeals(Integer isAllowWalkingMeals) {
		this.isAllowWalkingMeals = isAllowWalkingMeals;
	}

	public Integer getIsWaiveMP() {
		return isWaiveMP;
	}

	public void setIsWaiveMP(Integer isWaiveMP) {
		this.isWaiveMP = isWaiveMP;
	}

	public Integer getIsNoBillingCutOffs() {
		return isNoBillingCutOffs;
	}

	public void setIsNoBillingCutOffs(Integer isNoBillingCutOffs) {
		this.isNoBillingCutOffs = isNoBillingCutOffs;
	}

	public Integer getIsEmailReportsToClient() {
		return isEmailReportsToClient;
	}

	public void setIsEmailReportsToClient(Integer isEmailReportsToClient) {
		this.isEmailReportsToClient = isEmailReportsToClient;
	}

	public Integer getIsZipReports() {
		return isZipReports;
	}

	public void setIsZipReports(Integer isZipReports) {
		this.isZipReports = isZipReports;
	}

	public Integer getIsSendCheckToClient() {
		return isSendCheckToClient;
	}

	public void setIsSendCheckToClient(Integer isSendCheckToClient) {
		this.isSendCheckToClient = isSendCheckToClient;
	}

	public String getCheckStubDetail() {
		return checkStubDetail;
	}

	public void setCheckStubDetail(String checkStubDetail) {
		this.checkStubDetail = checkStubDetail;
	}

	public Integer getIsOptionToWaiveMP() {
		return isOptionToWaiveMP;
	}

	public void setIsOptionToWaiveMP(Integer isOptionToWaiveMP) {
		this.isOptionToWaiveMP = isOptionToWaiveMP;
	}

	public String getJobNumber() {
		return jobNumber;
	}

	public void setJobNumber(String jobNumber) {
		this.jobNumber = jobNumber;
	}

	public Integer getIsUseFrenchHours() {
		return isUseFrenchHours;
	}

	public void setIsUseFrenchHours(Integer isUseFrenchHours) {
		this.isUseFrenchHours = isUseFrenchHours;
	}

	public Integer getIsIgnorePremiumOT() {
		return isIgnorePremiumOT;
	}

	public void setIsIgnorePremiumOT(Integer isIgnorePremiumOT) {
		this.isIgnorePremiumOT = isIgnorePremiumOT;
	}

	public Integer getIsForceZeroScale() {
		return isForceZeroScale;
	}

	public void setIsForceZeroScale(Integer isForceZeroScale) {
		this.isForceZeroScale = isForceZeroScale;
	}

	public Integer getIsCfwtExempt() {
		return isCfwtExempt;
	}

	public void setIsCfwtExempt(Integer isCfwtExempt) {
		this.isCfwtExempt = isCfwtExempt;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}

	public Integer getIsCFWTExempt() {
		return isCFWTExempt;
	}

	public void setIsCFWTExempt(Integer isCFWTExempt) {
		this.isCFWTExempt = isCFWTExempt;
	}

	public String getContactName() {
		return contactName;
	}

	public void setContactName(String contactName) {
		this.contactName = contactName;
	}

	public String getContactEmail() {
		return contactEmail;
	}

	public void setContactEmail(String contactEmail) {
		this.contactEmail = contactEmail;
	}

	public String getContactPhone() {
		return contactPhone;
	}

	public void setContactPhone(String contactPhone) {
		this.contactPhone = contactPhone;
	}

	public String getStartOfProducersWeek() {
		return startOfProducersWeek;
	}

	public void setStartOfProducersWeek(String startOfProducersWeek) {
		this.startOfProducersWeek = startOfProducersWeek;
	}

	public String getAmJobNumber() {
		return amJobNumber;
	}

	public void setAmJobNumber(String amJobNumber) {
		this.amJobNumber = amJobNumber;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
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

	public Integer getIsAllowPayBelowScale() {
		return isAllowPayBelowScale;
	}

	public void setIsAllowPayBelowScale(Integer isAllowPayBelowScale) {
		this.isAllowPayBelowScale = isAllowPayBelowScale;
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

	public Integer getIsDefaulOnProd() {
		return isDefaulOnProd;
	}

	public void setIsDefaulOnProd(Integer isDefaulOnProd) {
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

	public String getTk1Name() {
		return tk1Name;
	}

	public void setTk1Name(String tk1Name) {
		this.tk1Name = tk1Name;
	}

	public Integer getTk1Allow() {
		return tk1Allow;
	}

	public void setTk1Allow(Integer tk1Allow) {
		this.tk1Allow = tk1Allow;
	}

	public String getTk2Name() {
		return tk2Name;
	}

	public void setTk2Name(String tk2Name) {
		this.tk2Name = tk2Name;
	}

	public Integer getTk2Allow() {
		return tk2Allow;
	}

	public void setTk2Allow(Integer tk2Allow) {
		this.tk2Allow = tk2Allow;
	}

	public String getTk3Name() {
		return tk3Name;
	}

	public void setTk3Name(String tk3Name) {
		this.tk3Name = tk3Name;
	}

	public Integer getTk3Allow() {
		return tk3Allow;
	}

	public void setTk3Allow(Integer tk3Allow) {
		this.tk3Allow = tk3Allow;
	}

	public String getTk4Name() {
		return tk4Name;
	}

	public void setTk4Name(String tk4Name) {
		this.tk4Name = tk4Name;
	}

	public Integer getTk4Allow() {
		return tk4Allow;
	}

	public void setTk4Allow(Integer tk4Allow) {
		this.tk4Allow = tk4Allow;
	}

	public String getTk5Name() {
		return tk5Name;
	}

	public void setTk5Name(String tk5Name) {
		this.tk5Name = tk5Name;
	}

	public Integer getTk5Allow() {
		return tk5Allow;
	}

	public void setTk5Allow(Integer tk5Allow) {
		this.tk5Allow = tk5Allow;
	}

	public String getTk6Name() {
		return tk6Name;
	}

	public void setTk6Name(String tk6Name) {
		this.tk6Name = tk6Name;
	}

	public Integer getTk6Allow() {
		return tk6Allow;
	}

	public void setTk6Allow(Integer tk6Allow) {
		this.tk6Allow = tk6Allow;
	}

	public String getTk7Name() {
		return tk7Name;
	}

	public void setTk7Name(String tk7Name) {
		this.tk7Name = tk7Name;
	}

	public Integer getTk7Allow() {
		return tk7Allow;
	}

	public void setTk7Allow(Integer tk7Allow) {
		this.tk7Allow = tk7Allow;
	}

	public String getTk8Name() {
		return tk8Name;
	}

	public void setTk8Name(String tk8Name) {
		this.tk8Name = tk8Name;
	}

	public Integer getTk8Allow() {
		return tk8Allow;
	}

	public void setTk8Allow(Integer tk8Allow) {
		this.tk8Allow = tk8Allow;
	}

	public String getTk9Name() {
		return tk9Name;
	}

	public void setTk9Name(String tk9Name) {
		this.tk9Name = tk9Name;
	}

	public Integer getTk9Allow() {
		return tk9Allow;
	}

	public void setTk9Allow(Integer tk9Allow) {
		this.tk9Allow = tk9Allow;
	}

	public String getTk10Name() {
		return tk10Name;
	}

	public void setTk10Name(String tk10Name) {
		this.tk10Name = tk10Name;
	}

	public Integer getTk10Allow() {
		return tk10Allow;
	}

	public void setTk10Allow(Integer tk10Allow) {
		this.tk10Allow = tk10Allow;
	}

	public Integer getTk1Req() {
		return tk1Req;
	}

	public void setTk1Req(Integer tk1Req) {
		this.tk1Req = tk1Req;
	}

	public Integer getTk2Req() {
		return tk2Req;
	}

	public void setTk2Req(Integer tk2Req) {
		this.tk2Req = tk2Req;
	}

	public Integer getTk3Req() {
		return tk3Req;
	}

	public void setTk3Req(Integer tk3Req) {
		this.tk3Req = tk3Req;
	}

	public Integer getTk4Req() {
		return tk4Req;
	}

	public void setTk4Req(Integer tk4Req) {
		this.tk4Req = tk4Req;
	}

	public Integer getTk5Req() {
		return tk5Req;
	}

	public void setTk5Req(Integer tk5Req) {
		this.tk5Req = tk5Req;
	}

	public Integer getTk6Req() {
		return tk6Req;
	}

	public void setTk6Req(Integer tk6Req) {
		this.tk6Req = tk6Req;
	}

	public Integer getTk7Req() {
		return tk7Req;
	}

	public void setTk7Req(Integer tk7Req) {
		this.tk7Req = tk7Req;
	}

	public Integer getTk8Req() {
		return tk8Req;
	}

	public void setTk8Req(Integer tk8Req) {
		this.tk8Req = tk8Req;
	}

	public Integer getTk9Req() {
		return tk9Req;
	}

	public void setTk9Req(Integer tk9Req) {
		this.tk9Req = tk9Req;
	}

	public Integer getTk10Req() {
		return tk10Req;
	}

	public void setTk10Req(Integer tk10Req) {
		this.tk10Req = tk10Req;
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

	public String getProjectUserId() {
		return projectUserId;
	}

	public void setProjectUserId(String projectUserId) {
		this.projectUserId = projectUserId;
	}

	public String getLocationId() {
		return locationId;
	}

	public void setLocationId(String locationId) {
		this.locationId = locationId;
	}

	public Integer getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public Integer getIsUseCostCodeMapping() {
		return isUseCostCodeMapping;
	}

	public void setIsUseCostCodeMapping(Integer isUseCostCodeMapping) {
		this.isUseCostCodeMapping = isUseCostCodeMapping;
	}

	public Integer getIsTravelAtOTpremiumRate() {
		return isTravelAtOTpremiumRate;
	}

	public void setIsTravelAtOTpremiumRate(Integer isTravelAtOTpremiumRate) {
		this.isTravelAtOTpremiumRate = isTravelAtOTpremiumRate;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public String getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(String updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Long getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Long reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public Integer getTrackingKeySetId() {
		return trackingKeySetId;
	}

	public void setTrackingKeySetId(Integer trackingKeySetId) {
		this.trackingKeySetId = trackingKeySetId;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

	public Integer getBudgetTypeId() {
		return budgetTypeId;
	}

	public void setBudgetTypeId(Integer budgetTypeId) {
		this.budgetTypeId = budgetTypeId;
	}

	public Integer getContractTypeId() {
		return contractTypeId;
	}

	public void setContractTypeId(Integer contractTypeId) {
		this.contractTypeId = contractTypeId;
	}

	public Integer getProjectSpecialRuleId() {
		return projectSpecialRuleId;
	}

	public void setProjectSpecialRuleId(Integer projectSpecialRuleId) {
		this.projectSpecialRuleId = projectSpecialRuleId;
	}

	public Integer getProjectCategoryId() {
		return projectCategoryId;
	}

	public void setProjectCategoryId(Integer projectCategoryId) {
		this.projectCategoryId = projectCategoryId;
	}

	public Integer getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
	}

	public String getSignatoryNumber() {
		return signatoryNumber;
	}

	public void setSignatoryNumber(String signatoryNumber) {
		this.signatoryNumber = signatoryNumber;
	}

	public String getReportGroupName() {
		return reportGroupName;
	}

	public void setReportGroupName(String reportGroupName) {
		this.reportGroupName = reportGroupName;
	}

	public Integer getIsAllowSpecialCharacterTKValues() {
		return isAllowSpecialCharacterTKValues;
	}

	public void setIsAllowSpecialCharacterTKValues(Integer isAllowSpecialCharacterTKValues) {
		this.isAllowSpecialCharacterTKValues = isAllowSpecialCharacterTKValues;
	}

	public Integer getExtrasProjectTypeId() {
		return extrasProjectTypeId;
	}

	public void setExtrasProjectTypeId(Integer extrasProjectTypeId) {
		this.extrasProjectTypeId = extrasProjectTypeId;
	}

	public Integer getIsTaxIncentiveProject() {
		return isTaxIncentiveProject;
	}

	public void setIsTaxIncentiveProject(Integer isTaxIncentiveProject) {
		this.isTaxIncentiveProject = isTaxIncentiveProject;
	}

	public Integer getIsOnboardedToStudioPlus() {
		return isOnboardedToStudioPlus;
	}

	public void setIsOnboardedToStudioPlus(Integer isOnboardedToStudioPlus) {
		this.isOnboardedToStudioPlus = isOnboardedToStudioPlus;
	}

	public Integer getIsWhiteListedForVerification() {
		return isWhiteListedForVerification;
	}

	public void setIsWhiteListedForVerification(Integer isWhiteListedForVerification) {
		this.isWhiteListedForVerification = isWhiteListedForVerification;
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

	public String getEstimatedWrapDate() {
		return estimatedWrapDate;
	}

	public void setEstimatedWrapDate(String estimatedWrapDate) {
		this.estimatedWrapDate = estimatedWrapDate;
	}
}
