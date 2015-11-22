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
	private Long clientProductionJobNumber;
	private Long clientBillingcontractId;
	private Long wcGroupId;
	private Long costGroupId;
	private Long amJobNumber;
	private Long unionJurisdictionId;// Location Id
	private Long diskFormatId;

	private String projectName;
	private String jobNumber;
	private String signatoryNumber;
	private String contractName;
	private String description;
	private String contractPhone;
	private String contractEmail;
	private String contractType;
	private String budget;
	private String projectCategory;
	private String projectSpecialRule;
	private String creditTerms;
	private String workersCompensationTypeCode;
	private String defaultWorkZone;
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
	private String amDepartment;
	private String checkStubDetail;

	private Date startOfProducersWeek;
	private Date principalPhotoStartDate;

	private BigDecimal defaultTimeIn;
	private BigDecimal defaultTimeM1Out;
	private BigDecimal defaultTimeM1In;
	private BigDecimal defaultTimeOut;

	private int isUseFrenchHours;
	private int isAllowWalkingMeals;
	private int isOptionToWaiveMP;
	private int isWaiveMP;
	private int isIgnorePremiumOT;
	private int isTravelAtOTpremiumRate;
	private int isForceZeroScale;
	private int isDefaulOnProd;
	private int isAllowPayBelowScale;
	private int isUseCostCodeMapping;
	private int isAllowClientUse;
	private int isDefaultSUIOnResident;
	private int isDefaultWCOnResident;
	private int isNoBillingCutOffs;
	private int isSendCheckToClient;
	private int isEmailReportsToClient;
	private int isZipReports;
	private int isCalculateFlatPercent;
	private int isActive;
	private int isInternalUse;
	private int isCFWTExempt;
	private int isSickTimeAccrual;
	private int isSession;
	private int deleted = 0;
	private int updateCount = 0;
	private Date updateDateTime = new Date();
	private Long updateUser;

	public Date getStartOfProducersWeek() {
		return startOfProducersWeek;
	}

	public void setStartOfProducersWeek(Date startOfProducersWeek) {
		this.startOfProducersWeek = startOfProducersWeek;
	}

	public int getIsOptionToWaiveMP() {
		return isOptionToWaiveMP;
	}

	public void setIsOptionToWaiveMP(int isOptionToWaiveMP) {
		this.isOptionToWaiveMP = isOptionToWaiveMP;
	}

	public int getIsSendCheckToClient() {
		return isSendCheckToClient;
	}

	public void setIsSendCheckToClient(int isSendCheckToClient) {
		this.isSendCheckToClient = isSendCheckToClient;
	}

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

	public Long getClientProductionJobNumber() {
		return clientProductionJobNumber;
	}

	public void setClientProductionJobNumber(Long clientProductionJobNumber) {
		this.clientProductionJobNumber = clientProductionJobNumber;
	}

	public Long getClientBillingcontractId() {
		return clientBillingcontractId;
	}

	public void setClientBillingcontractId(Long clientBillingcontractId) {
		this.clientBillingcontractId = clientBillingcontractId;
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

	public Long getAmJobNumber() {
		return amJobNumber;
	}

	public void setAmJobNumber(Long amJobNumber) {
		this.amJobNumber = amJobNumber;
	}

	public Long getUnionJurisdictionId() {
		return unionJurisdictionId;
	}

	public void setUnionJurisdictionId(Long unionJurisdictionId) {
		this.unionJurisdictionId = unionJurisdictionId;
	}

	public Long getDiskFormatId() {
		return diskFormatId;
	}

	public void setDiskFormatId(Long diskFormatId) {
		this.diskFormatId = diskFormatId;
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

	public String getContractName() {
		return contractName;
	}

	public void setContractName(String contractName) {
		this.contractName = contractName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getContractPhone() {
		return contractPhone;
	}

	public void setContractPhone(String contractPhone) {
		this.contractPhone = contractPhone;
	}

	public String getContractEmail() {
		return contractEmail;
	}

	public void setContractEmail(String contractEmail) {
		this.contractEmail = contractEmail;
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

	public String getCreditTerms() {
		return creditTerms;
	}

	public void setCreditTerms(String creditTerms) {
		this.creditTerms = creditTerms;
	}

	public String getWorkersCompensationTypeCode() {
		return workersCompensationTypeCode;
	}

	public void setWorkersCompensationTypeCode(
			String workersCompensationTypeCode) {
		this.workersCompensationTypeCode = workersCompensationTypeCode;
	}

	public String getDefaultWorkZone() {
		return defaultWorkZone;
	}

	public void setDefaultWorkZone(String defaultWorkZone) {
		this.defaultWorkZone = defaultWorkZone;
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

	public String getAmDepartment() {
		return amDepartment;
	}

	public void setAmDepartment(String amDepartment) {
		this.amDepartment = amDepartment;
	}

	public String getCheckStubDetail() {
		return checkStubDetail;
	}

	public void setCheckStubDetail(String checkStubDetail) {
		this.checkStubDetail = checkStubDetail;
	}

	public Date getPrincipalPhotoStartDate() {
		return principalPhotoStartDate;
	}

	public void setPrincipalPhotoStartDate(Date principalPhotoStartDate) {
		this.principalPhotoStartDate = principalPhotoStartDate;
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

	public int getIsDefaulOnProd() {
		return isDefaulOnProd;
	}

	public void setIsDefaulOnProd(int isDefaulOnProd) {
		this.isDefaulOnProd = isDefaulOnProd;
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

	public int getIsSession() {
		return isSession;
	}

	public void setIsSession(int isSession) {
		this.isSession = isSession;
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

	public Date getUpdateDateTime() {
		return updateDateTime;
	}

	public void setUpdateDateTime(Date updateDateTime) {
		this.updateDateTime = updateDateTime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
