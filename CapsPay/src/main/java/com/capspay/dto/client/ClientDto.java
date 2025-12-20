package com.capspay.dto.client;

import java.io.Serializable;
import java.util.List;

public class ClientDto implements Serializable {
	
	private static final long serialVersionUID = 2756616980932534265L;

	private Integer clientId;
	private String clientName;
	private String clientType;
	private Integer clientTypeId;
	private Integer trackingKeySetId;
	private String wcompTypeCode;
	private Integer departmentId;
	private String amDepartment;
	private String userIdPrefix;
	private String timeCardSow;
	private String producersWeekSow;
	private String clientCoordinatorEmail;
	private String amCustomerNum;
	private Integer waiveMp;
	private Integer ignorePremiumOt;
	private Integer inclGoldHrsInWeeklyGty;
	private Integer calcFringes;
	private Integer calcTaxes;
	private Integer useCostcodeMapping;
	private Integer allowClientUse;
	private String projectSpecialRule;
	private Integer projectSpecialRuleId;
	private Integer hideGrossFromProjectUser;
	private String startOfProducersWeek;
	private String startOfWorkPeriod;
	private Integer unlockCommercialOccPayRates;
	private Integer isAutoTimecardRefresh;
	private Integer isAllowEmployeePunch;
	private Integer isForceSuiOnRes;
	private Integer isForceWcOnRes;
	private Integer isForceNoFringeCalc;
	private Integer isNoBillingCutoffs;
	private Integer isNoBillFutaCr;
	private Integer isSendCheckToClient;
	private String checkStubDetail;
	private String creditTerms;
	private String creditLimit;
	private Integer eorId;
	private Integer clientParentId;
	private Integer isUseShowMaint;
	private Integer isCalcFlatPercent;
	private Integer isActive;
	private Integer reportGroupId;
	private Integer diskFormatId;
	private Integer costGroupId;
	private Integer productLineId;
	private Integer wcGroupId;
	private String homeVenue;
	private String externalClientId;
	private Integer externalClientIdLen;
	private Integer clientBillingPoolId;
	private String createDate;
	private Integer wageBasePerClient;
	private String feinNumber;
	private Integer isSickTimeAccrual;
	private Integer isNegativeSickTimeWarning;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private String updateDatetime;
	private Integer updateUser;
	private Integer projectCount;
	private Integer invoiceCount;
	private Integer isEgnyte = 0;
	private String updateUserId;
	private Integer hasOutstandingBalance;
	private Long ccProdCo;
	private String clientParent;
	private String akaName;
	private Integer isAllowSpecialCharacterTKValues;
	
	private String message;
	
	private String trainingTrustLimitMetList;
	private List<ClientTrainingTrustLimitMetDto> clientTrainingTrustLimitMetDtoList;
	private Integer hasPayPeriod;
	private String payPeriodSOW;
	private String payPeriodStartDate;
	private Integer isAICPMember;
	private Integer isOnboardedToStudioPlus;
	private Integer isSelfInsured;
	private String originalSetupDate;
	private Integer isVolumeBasedRebate;
	private Integer isAutoSendInvoice;
	private Integer autoInvoiceReportGroupId;
	private Integer isOtAcrossProjects;
	private Integer isEnabledForAutomation;
	private String projectCategory;
	private Integer projectCategoryId;
	private Integer  isAicp401k;
	private Integer isUseNondiscretionaryPaycodes;

	private Integer achDebitConsolidateToOneTransaction;
	private Integer externalId;
	private Integer parentClientOrgId;
	private Integer clientOrgId;
	private Integer clientSickTimePoolId;
	private String achDebitNotes;
	Integer achDebitSpecialRequirements;
	Integer clientProdId;
	Integer clientR10Id;
	Double maxInvoiceAmt;

	private Integer isAllowProjectCreationOnExtPortal;
	private boolean isUpdateFMSOrg;

	private Integer isPaySheetPerTimecard;
	private Integer contractCount;

	private Integer isStandardTime;

	private Integer is111LineProducerOtApproved;

	private Integer is111MpApproved;

	private Integer oTRuleIs111LineProducerOtApproved;

	private Integer mPRuleIs111MpApproved;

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

	public String getClientType() {
		return clientType;
	}

	public void setClientType(String clientType) {
		this.clientType = clientType;
	}

	public Integer getClientTypeId() {
		return clientTypeId;
	}

	public void setClientTypeId(Integer clientTypeId) {
		this.clientTypeId = clientTypeId;
	}

	public Integer getTrackingKeySetId() {
		return trackingKeySetId;
	}

	public void setTrackingKeySetId(Integer trackingKeySetId) {
		this.trackingKeySetId = trackingKeySetId;
	}

	public String getWcompTypeCode() {
		return wcompTypeCode;
	}

	public void setWcompTypeCode(String wcompTypeCode) {
		this.wcompTypeCode = wcompTypeCode;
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

	public String getUserIdPrefix() {
		return userIdPrefix;
	}

	public void setUserIdPrefix(String userIdPrefix) {
		this.userIdPrefix = userIdPrefix;
	}

	public String getTimeCardSow() {
		return timeCardSow;
	}

	public void setTimeCardSow(String timeCardSow) {
		this.timeCardSow = timeCardSow;
	}

	public String getProducersWeekSow() {
		return producersWeekSow;
	}

	public void setProducersWeekSow(String producersWeekSow) {
		this.producersWeekSow = producersWeekSow;
	}

	public String getClientCoordinatorEmail() {
		return clientCoordinatorEmail;
	}

	public void setClientCoordinatorEmail(String clientCoordinatorEmail) {
		this.clientCoordinatorEmail = clientCoordinatorEmail;
	}

	public String getAmCustomerNum() {
		return amCustomerNum;
	}

	public void setAmCustomerNum(String amCustomerNum) {
		this.amCustomerNum = amCustomerNum;
	}

	public Integer getWaiveMp() {
		return waiveMp;
	}

	public void setWaiveMp(Integer waiveMp) {
		this.waiveMp = waiveMp;
	}

	public Integer getIgnorePremiumOt() {
		return ignorePremiumOt;
	}

	public void setIgnorePremiumOt(Integer ignorePremiumOt) {
		this.ignorePremiumOt = ignorePremiumOt;
	}

	public Integer getInclGoldHrsInWeeklyGty() {
		return inclGoldHrsInWeeklyGty;
	}

	public void setInclGoldHrsInWeeklyGty(Integer inclGoldHrsInWeeklyGty) {
		this.inclGoldHrsInWeeklyGty = inclGoldHrsInWeeklyGty;
	}

	public Integer getCalcFringes() {
		return calcFringes;
	}

	public void setCalcFringes(Integer calcFringes) {
		this.calcFringes = calcFringes;
	}

	public Integer getCalcTaxes() {
		return calcTaxes;
	}

	public void setCalcTaxes(Integer calcTaxes) {
		this.calcTaxes = calcTaxes;
	}

	public Integer getUseCostcodeMapping() {
		return useCostcodeMapping;
	}

	public void setUseCostcodeMapping(Integer useCostcodeMapping) {
		this.useCostcodeMapping = useCostcodeMapping;
	}

	public Integer getAllowClientUse() {
		return allowClientUse;
	}

	public void setAllowClientUse(Integer allowClientUse) {
		this.allowClientUse = allowClientUse;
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

	public Integer getHideGrossFromProjectUser() {
		return hideGrossFromProjectUser;
	}

	public void setHideGrossFromProjectUser(Integer hideGrossFromProjectUser) {
		this.hideGrossFromProjectUser = hideGrossFromProjectUser;
	}

	public String getStartOfProducersWeek() {
		return startOfProducersWeek;
	}

	public void setStartOfProducersWeek(String startOfProducersWeek) {
		this.startOfProducersWeek = startOfProducersWeek;
	}

	public String getStartOfWorkPeriod() {
		return startOfWorkPeriod;
	}

	public void setStartOfWorkPeriod(String startOfWorkPeriod) {
		this.startOfWorkPeriod = startOfWorkPeriod;
	}

	public Integer getUnlockCommercialOccPayRates() {
		return unlockCommercialOccPayRates;
	}

	public void setUnlockCommercialOccPayRates(
			Integer unlockCommercialOccPayRates) {
		this.unlockCommercialOccPayRates = unlockCommercialOccPayRates;
	}

	public Integer getIsAutoTimecardRefresh() {
		return isAutoTimecardRefresh;
	}

	public void setIsAutoTimecardRefresh(Integer isAutoTimecardRefresh) {
		this.isAutoTimecardRefresh = isAutoTimecardRefresh;
	}

	public Integer getIsAllowEmployeePunch() {
		return isAllowEmployeePunch;
	}

	public void setIsAllowEmployeePunch(Integer isAllowEmployeePunch) {
		this.isAllowEmployeePunch = isAllowEmployeePunch;
	}

	public Integer getIsForceSuiOnRes() {
		return isForceSuiOnRes;
	}

	public void setIsForceSuiOnRes(Integer isForceSuiOnRes) {
		this.isForceSuiOnRes = isForceSuiOnRes;
	}

	public Integer getIsForceWcOnRes() {
		return isForceWcOnRes;
	}

	public void setIsForceWcOnRes(Integer isForceWcOnRes) {
		this.isForceWcOnRes = isForceWcOnRes;
	}

	public Integer getIsForceNoFringeCalc() {
		return isForceNoFringeCalc;
	}

	public void setIsForceNoFringeCalc(Integer isForceNoFringeCalc) {
		this.isForceNoFringeCalc = isForceNoFringeCalc;
	}

	public Integer getIsNoBillingCutoffs() {
		return isNoBillingCutoffs;
	}

	public void setIsNoBillingCutoffs(Integer isNoBillingCutoffs) {
		this.isNoBillingCutoffs = isNoBillingCutoffs;
	}

	public Integer getIsNoBillFutaCr() {
		return isNoBillFutaCr;
	}

	public void setIsNoBillFutaCr(Integer isNoBillFutaCr) {
		this.isNoBillFutaCr = isNoBillFutaCr;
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

	public String getCreditTerms() {
		return creditTerms;
	}

	public void setCreditTerms(String creditTerms) {
		this.creditTerms = creditTerms;
	}

	public String getCreditLimit() {
		return creditLimit;
	}

	public void setCreditLimit(String creditLimit) {
		this.creditLimit = creditLimit;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public Integer getClientParentId() {
		return clientParentId;
	}

	public void setClientParentId(Integer clientParentId) {
		this.clientParentId = clientParentId;
	}

	public Integer getIsUseShowMaint() {
		return isUseShowMaint;
	}

	public void setIsUseShowMaint(Integer isUseShowMaint) {
		this.isUseShowMaint = isUseShowMaint;
	}

	public Integer getIsCalcFlatPercent() {
		return isCalcFlatPercent;
	}

	public void setIsCalcFlatPercent(Integer isCalcFlatPercent) {
		this.isCalcFlatPercent = isCalcFlatPercent;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}

	public Integer getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Integer reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public Integer getDiskFormatId() {
		return diskFormatId;
	}

	public void setDiskFormatId(Integer diskFormatId) {
		this.diskFormatId = diskFormatId;
	}

	public Integer getCostGroupId() {
		return costGroupId;
	}

	public void setCostGroupId(Integer costGroupId) {
		this.costGroupId = costGroupId;
	}

	public Integer getProductLineId() {
		return productLineId;
	}

	public void setProductLineId(Integer productLineId) {
		this.productLineId = productLineId;
	}

	public Integer getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Integer wcGroupId) {
		this.wcGroupId = wcGroupId;
	}

	public String getHomeVenue() {
		return homeVenue;
	}

	public void setHomeVenue(String homeVenue) {
		this.homeVenue = homeVenue;
	}

	public String getExternalClientId() {
		return externalClientId;
	}

	public void setExternalClientId(String externalClientId) {
		this.externalClientId = externalClientId;
	}

	public Integer getExternalClientIdLen() {
		return externalClientIdLen;
	}

	public void setExternalClientIdLen(Integer externalClientIdLen) {
		this.externalClientIdLen = externalClientIdLen;
	}

	public Integer getClientBillingPoolId() {
		return clientBillingPoolId;
	}

	public void setClientBillingPoolId(Integer clientBillingPoolId) {
		this.clientBillingPoolId = clientBillingPoolId;
	}

	public String getCreateDate() {
		return createDate;
	}

	public void setCreateDate(String createDate) {
		this.createDate = createDate;
	}

	public Integer getWageBasePerClient() {
		return wageBasePerClient;
	}

	public void setWageBasePerClient(Integer wageBasePerClient) {
		this.wageBasePerClient = wageBasePerClient;
	}

	public String getFeinNumber() {
		return feinNumber;
	}

	public void setFeinNumber(String feinNumber) {
		this.feinNumber = feinNumber;
	}

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public Integer getIsNegativeSickTimeWarning() {
		return isNegativeSickTimeWarning;
	}

	public void setIsNegativeSickTimeWarning(Integer isNegativeSickTimeWarning) {
		this.isNegativeSickTimeWarning = isNegativeSickTimeWarning;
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

	public Integer getProjectCount() {
		return projectCount;
	}

	public void setProjectCount(Integer projectCount) {
		this.projectCount = projectCount;
	}

	public Integer getInvoiceCount() {
		return invoiceCount;
	}

	public void setInvoiceCount(Integer invoiceCount) {
		this.invoiceCount = invoiceCount;
	}

	public Integer getIsEgnyte() {
		return isEgnyte;
	}

	public void setIsEgnyte(Integer isEgnyte) {
		this.isEgnyte = isEgnyte;
	}

	public String getUpdateUserId() {
		return updateUserId;
	}

	public void setUpdateUserId(String updateUserId) {
		this.updateUserId = updateUserId;
	}

	public Integer getHasOutstandingBalance() {
		return hasOutstandingBalance;
	}

	public void setHasOutstandingBalance(Integer hasOutstandingBalance) {
		this.hasOutstandingBalance = hasOutstandingBalance;
	}

	public Long getCcProdCo() {
		return ccProdCo;
	}

	public void setCcProdCo(Long ccProdCo) {
		this.ccProdCo = ccProdCo;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public String getClientParent() {
		return clientParent;
	}

	public void setClientParent(String clientParent) {
		this.clientParent = clientParent;
	}

	public String getAkaName() {
		return akaName;
	}

	public void setAkaName(String akaName) {
		this.akaName = akaName;
	}

	public Integer getIsAllowSpecialCharacterTKValues() {
		return isAllowSpecialCharacterTKValues;
	}

	public void setIsAllowSpecialCharacterTKValues(Integer isAllowSpecialCharacterTKValues) {
		this.isAllowSpecialCharacterTKValues = isAllowSpecialCharacterTKValues;
	}

	public String getTrainingTrustLimitMetList() {
		return trainingTrustLimitMetList;
	}

	public void setTrainingTrustLimitMetList(String trainingTrustLimitMetList) {
		this.trainingTrustLimitMetList = trainingTrustLimitMetList;
	}

	public List<ClientTrainingTrustLimitMetDto> getClientTrainingTrustLimitMetDtoList() {
		return clientTrainingTrustLimitMetDtoList;
	}

	public void setClientTrainingTrustLimitMetDtoList(
			List<ClientTrainingTrustLimitMetDto> clientTrainingTrustLimitMetDtoList) {
		this.clientTrainingTrustLimitMetDtoList = clientTrainingTrustLimitMetDtoList;
	}
	public Integer getHasPayPeriod() {
		return hasPayPeriod;
	}

	public void setHasPayPeriod(Integer hasPayPeriod) {
		this.hasPayPeriod = hasPayPeriod;
	}

	public String getPayPeriodSOW() {
		return payPeriodSOW;
	}

	public void setPayPeriodSOW(String payPeriodSOW) {
		this.payPeriodSOW = payPeriodSOW;
	}

	public String getPayPeriodStartDate() {
		return payPeriodStartDate;
	}

	public void setPayPeriodStartDate(String payPeriodStartDate) {
		this.payPeriodStartDate = payPeriodStartDate;
	}

	public Integer getIsAICPMember() {
		return isAICPMember;
	}

	public void setIsAICPMember(Integer isAICPMember) {
		this.isAICPMember = isAICPMember;
	}

	public Integer getIsOnboardedToStudioPlus() {
		return isOnboardedToStudioPlus;
	}

	public void setIsOnboardedToStudioPlus(Integer isOnboardedToStudioPlus) {
		this.isOnboardedToStudioPlus = isOnboardedToStudioPlus;
	}

	public Integer getIsSelfInsured() {
		return isSelfInsured;
	}

	public void setIsSelfInsured(Integer isSelfInsured) {
		this.isSelfInsured = isSelfInsured;
	}

	public String getOriginalSetupDate() {
		return originalSetupDate;
	}

	public void setOriginalSetupDate(String originalSetupDate) {
		this.originalSetupDate = originalSetupDate;
	}

	public Integer getIsVolumeBasedRebate() {
		return isVolumeBasedRebate;
	}

	public void setIsVolumeBasedRebate(Integer isVolumeBasedRebate) {
		this.isVolumeBasedRebate = isVolumeBasedRebate;
	}

	public Integer getIsAutoSendInvoice() {
		return isAutoSendInvoice;
	}

	public void setIsAutoSendInvoice(Integer isAutoSendInvoice) {
		this.isAutoSendInvoice = isAutoSendInvoice;
	}

	public Integer getAutoInvoiceReportGroupId() {
		return autoInvoiceReportGroupId;
	}

	public void setAutoInvoiceReportGroupId(Integer autoInvoiceReportGroupId) {
		this.autoInvoiceReportGroupId = autoInvoiceReportGroupId;
	}

	public Integer getIsOtAcrossProjects() {
		return isOtAcrossProjects;
	}

	public void setIsOtAcrossProjects(Integer isOtAcrossProjects) {
		this.isOtAcrossProjects = isOtAcrossProjects;
	}

	public Integer getIsEnabledForAutomation() {
		return isEnabledForAutomation;
	}

	public void setIsEnabledForAutomation(Integer isEnabledForAutomation) {
		this.isEnabledForAutomation = isEnabledForAutomation;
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

	public Integer getIsAicp401k() {
		return isAicp401k;
	}

	public void setIsAicp401k(Integer isAicp401k) {
		this.isAicp401k = isAicp401k;
	}

	public Integer getIsUseNondiscretionaryPaycodes() {
		return isUseNondiscretionaryPaycodes;
	}

	public void setIsUseNondiscretionaryPaycodes(Integer isUseNondiscretionaryPaycodes) {
		this.isUseNondiscretionaryPaycodes = isUseNondiscretionaryPaycodes;
	}

	public Integer getAchDebitConsolidateToOneTransaction() {
		return achDebitConsolidateToOneTransaction;
	}

	public void setAchDebitConsolidateToOneTransaction(Integer achDebitConsolidateToOneTransaction) {
		this.achDebitConsolidateToOneTransaction = achDebitConsolidateToOneTransaction;
	}

	public Integer getExternalId() {
		return externalId;
	}

	public void setExternalId(Integer externalId) {
		this.externalId = externalId;
	}

	public Integer getParentClientOrgId() {
		return parentClientOrgId;
	}

	public void setParentClientOrgId(Integer parentClientOrgId) {
		this.parentClientOrgId = parentClientOrgId;
	}

	public Integer getClientOrgId() {
		return clientOrgId;
	}

	public void setClientOrgId(Integer clientOrgId) {
		this.clientOrgId = clientOrgId;
	}

	public Integer getClientSickTimePoolId() {
		return clientSickTimePoolId;
	}

	public void setClientSickTimePoolId(Integer clientSickTimePoolId) {
		this.clientSickTimePoolId = clientSickTimePoolId;
	}

	public String getAchDebitNotes() {
		return achDebitNotes;
	}

	public void setAchDebitNotes(String achDebitNotes) {
		this.achDebitNotes = achDebitNotes;
	}

	public Integer getAchDebitSpecialRequirements() {
		return achDebitSpecialRequirements;
	}

	public void setAchDebitSpecialRequirements(Integer achDebitSpecialRequirements) {
		this.achDebitSpecialRequirements = achDebitSpecialRequirements;
	}

	public Integer getClientProdId() {
		return clientProdId;
	}

	public void setClientProdId(Integer clientProdId) {
		this.clientProdId = clientProdId;
	}

	public Integer getClientR10Id() {
		return clientR10Id;
	}

	public void setClientR10Id(Integer clientR10Id) {
		this.clientR10Id = clientR10Id;
	}

	public Double getMaxInvoiceAmt() {
		return maxInvoiceAmt;
	}

	public void setMaxInvoiceAmt(Double maxInvoiceAmt) {
		this.maxInvoiceAmt = maxInvoiceAmt;
	}

	public Integer getIsAllowProjectCreationOnExtPortal() {
		return isAllowProjectCreationOnExtPortal;
	}

	public void setIsAllowProjectCreationOnExtPortal(Integer isAllowProjectCreationOnExtPortal) {
		this.isAllowProjectCreationOnExtPortal = isAllowProjectCreationOnExtPortal;
	}

	public boolean getIsUpdateFMSOrg() {
		return isUpdateFMSOrg;
	}

	public void setIsUpdateFMSOrg(boolean isUpdateFMSOrg) {
		this.isUpdateFMSOrg = isUpdateFMSOrg;
	}


	public Integer getIsPaySheetPerTimecard() {
		return isPaySheetPerTimecard;
	}

	public void setIsPaySheetPerTimecard(Integer isPaySheetPerTimecard) {
		this.isPaySheetPerTimecard = isPaySheetPerTimecard;
	}

	public Integer getContractCount() {
		return contractCount;
	}

	public void setContractCount(Integer contractCount) {
		this.contractCount = contractCount;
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

	public Integer getoTRuleIs111LineProducerOtApproved() {
		return oTRuleIs111LineProducerOtApproved;
	}

	public void setoTRuleIs111LineProducerOtApproved(Integer oTRuleIs111LineProducerOtApproved) {
		this.oTRuleIs111LineProducerOtApproved = oTRuleIs111LineProducerOtApproved;
	}

	public Integer getmPRuleIs111MpApproved() {
		return mPRuleIs111MpApproved;
	}

	public void setmPRuleIs111MpApproved(Integer mPRuleIs111MpApproved) {
		this.mPRuleIs111MpApproved = mPRuleIs111MpApproved;
	}
}