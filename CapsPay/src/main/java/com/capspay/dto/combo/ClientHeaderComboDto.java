package com.capspay.dto.combo;

import java.io.Serializable;
import java.math.BigDecimal;
import javax.persistence.Column;

public class ClientHeaderComboDto implements Serializable {

	private static final long serialVersionUID = -3906755894687096063L;

	private Integer clientId;
	private String clientName;
	private Integer clientTypeId;
	private String clientType;
	private Integer trackingKeySetId;
	private String userIdPrefix;
	private Integer isSickTimeAccrual;
	private Integer isUseShowMaint;
	private Integer useCostcodeMapping;
	private Integer ignorePremiumOt;
	private Integer departmentId;
	private String amDepartment;
	private Integer diskFormatId;
	private Integer reportGroupId;
	private Long costGroupId;
	private String wcompTypeCode;
	private String timeCardSow;
	private Integer waiveMp;
	private Integer calcFringes;
	private Integer calcTaxes;
	private Integer allowClientUse;
	private Integer projectSpecialRuleId;
	private String projectSpecialRule;
	private String amCustomerNum;
	private String clientCoordinatorEmail;
	private Integer clientParentId;
	private String producersWeekSow;
	private Integer inclGoldHrsInWeeklyGty;
	private Integer hideGrossFromProjectUser;
	private String startOfProducersWeek;
	private Integer unlockCommercialOccPayRates;
	private Integer eorId;
	private Integer clientBillingPoolId;
	private Integer productLineId;
	private Integer wcGroupId;
	private String homeVenue;
	private Integer isAutoTimecardRefresh;
	private Integer isSendCheckToClient;
	private String checkStubDetail;
	private Integer isNoBillingCutoffs;
	private Integer isCalcFlatPercent;
	private Integer isAllowEmployeePunch;
	private Integer isForceSuiOnRes;
	private Integer isForceWcOnRes;
	private Integer isForceNoFringeCalc;
	private Integer isNoBillFutaCr;
	private Integer isActive;
	private String externalClientId;
	private Integer externalClientIdLen;
	private BigDecimal creditLimit;
	private String creditTerms;
	private String createDate;
	private String startOfWorkPeriod;
	private Integer deleted;
	private Integer updateCount;
	private String updateUserId;
	private String updateDatetime;
	private Integer projectCount;
	private Integer wageBasePerClient;
	private String feinNumber;
	private Integer invoiceGroupCount;
	private Integer isHasOutstandingBalance;
	private Integer isACHDebitConsolidateToOneTransaction;
	private Integer isACHDebitSpecialRequirements;
	private String achDebitNotes;
	private Integer isAllowSpecialCharacterTKValues;
	private Integer clientOrgId;
	private Integer parentClientOrgId;
	private Integer isOnboardedToStudioPlus;
	private Integer projectCategoryId;
	private Integer isEnabledForAutomation;
	private Integer isUseNondiscretionaryPaycodes;
	private Integer isPaySheetPerTimecard;
	private Integer hasPayPeriod;
	private String payPeriodSOW;

	private Integer isStandardTime;

	public Integer getIsAllowSpecialCharacterTKValues() {
		return isAllowSpecialCharacterTKValues;
	}

	public void setIsAllowSpecialCharacterTKValues(Integer isAllowSpecialCharacterTKValues) {
		this.isAllowSpecialCharacterTKValues = isAllowSpecialCharacterTKValues;
	}

	public Long getCostGroupId() {
		return costGroupId;
	}

	public void setCostGroupId(Long costGroupId) {
		this.costGroupId = costGroupId;
	}

	public String getWcompTypeCode() {
		return wcompTypeCode;
	}

	public void setWcompTypeCode(String wcompTypeCode) {
		this.wcompTypeCode = wcompTypeCode;
	}

	public String getTimeCardSow() {
		return timeCardSow;
	}

	public void setTimeCardSow(String timeCardSow) {
		this.timeCardSow = timeCardSow;
	}

	public Integer getWaiveMp() {
		return waiveMp;
	}

	public void setWaiveMp(Integer waiveMp) {
		this.waiveMp = waiveMp;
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

	public String getAmCustomerNum() {
		return amCustomerNum;
	}

	public void setAmCustomerNum(String amCustomerNum) {
		this.amCustomerNum = amCustomerNum;
	}

	public String getClientCoordinatorEmail() {
		return clientCoordinatorEmail;
	}

	public void setClientCoordinatorEmail(String clientCoordinatorEmail) {
		this.clientCoordinatorEmail = clientCoordinatorEmail;
	}

	public Integer getClientParentId() {
		return clientParentId;
	}

	public void setClientParentId(Integer clientParentId) {
		this.clientParentId = clientParentId;
	}

	public String getProducersWeekSow() {
		return producersWeekSow;
	}

	public void setProducersWeekSow(String producersWeekSow) {
		this.producersWeekSow = producersWeekSow;
	}

	public Integer getInclGoldHrsInWeeklyGty() {
		return inclGoldHrsInWeeklyGty;
	}

	public void setInclGoldHrsInWeeklyGty(Integer inclGoldHrsInWeeklyGty) {
		this.inclGoldHrsInWeeklyGty = inclGoldHrsInWeeklyGty;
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

	public Integer getUnlockCommercialOccPayRates() {
		return unlockCommercialOccPayRates;
	}

	public void setUnlockCommercialOccPayRates(Integer unlockCommercialOccPayRates) {
		this.unlockCommercialOccPayRates = unlockCommercialOccPayRates;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public Integer getClientBillingPoolId() {
		return clientBillingPoolId;
	}

	public void setClientBillingPoolId(Integer clientBillingPoolId) {
		this.clientBillingPoolId = clientBillingPoolId;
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

	public Integer getIsAutoTimecardRefresh() {
		return isAutoTimecardRefresh;
	}

	public void setIsAutoTimecardRefresh(Integer isAutoTimecardRefresh) {
		this.isAutoTimecardRefresh = isAutoTimecardRefresh;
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

	public Integer getIsNoBillingCutoffs() {
		return isNoBillingCutoffs;
	}

	public void setIsNoBillingCutoffs(Integer isNoBillingCutoffs) {
		this.isNoBillingCutoffs = isNoBillingCutoffs;
	}

	public Integer getIsCalcFlatPercent() {
		return isCalcFlatPercent;
	}

	public void setIsCalcFlatPercent(Integer isCalcFlatPercent) {
		this.isCalcFlatPercent = isCalcFlatPercent;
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

	public Integer getIsNoBillFutaCr() {
		return isNoBillFutaCr;
	}

	public void setIsNoBillFutaCr(Integer isNoBillFutaCr) {
		this.isNoBillFutaCr = isNoBillFutaCr;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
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

	public BigDecimal getCreditLimit() {
		return creditLimit;
	}

	public void setCreditLimit(BigDecimal creditLimit) {
		this.creditLimit = creditLimit;
	}

	public String getCreditTerms() {
		return creditTerms;
	}

	public void setCreditTerms(String creditTerms) {
		this.creditTerms = creditTerms;
	}

	public String getCreateDate() {
		return createDate;
	}

	public void setCreateDate(String createDate) {
		this.createDate = createDate;
	}

	public String getStartOfWorkPeriod() {
		return startOfWorkPeriod;
	}

	public void setStartOfWorkPeriod(String startOfWorkPeriod) {
		this.startOfWorkPeriod = startOfWorkPeriod;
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

	public String getUpdateUserId() {
		return updateUserId;
	}

	public void setUpdateUserId(String updateUserId) {
		this.updateUserId = updateUserId;
	}

	public String getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(String updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getProjectCount() {
		return projectCount;
	}

	public void setProjectCount(Integer projectCount) {
		this.projectCount = projectCount;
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

	public Integer getInvoiceGroupCount() {
		return invoiceGroupCount;
	}

	public void setInvoiceGroupCount(Integer invoiceGroupCount) {
		this.invoiceGroupCount = invoiceGroupCount;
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

	public Integer getClientTypeId() {
		return clientTypeId;
	}

	public void setClientTypeId(Integer clientTypeId) {
		this.clientTypeId = clientTypeId;
	}

	public String getClientType() {
		return clientType;
	}

	public void setClientType(String clientType) {
		this.clientType = clientType;
	}

	public Integer getTrackingKeySetId() {
		return trackingKeySetId;
	}

	public void setTrackingKeySetId(Integer trackingKeySetId) {
		this.trackingKeySetId = trackingKeySetId;
	}

	public String getUserIdPrefix() {
		return userIdPrefix;
	}

	public void setUserIdPrefix(String userIdPrefix) {
		this.userIdPrefix = userIdPrefix;
	}

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public Integer getIsUseShowMaint() {
		return isUseShowMaint;
	}

	public void setIsUseShowMaint(Integer isUseShowMaint) {
		this.isUseShowMaint = isUseShowMaint;
	}

	public Integer getUseCostcodeMapping() {
		return useCostcodeMapping;
	}

	public void setUseCostcodeMapping(Integer useCostcodeMapping) {
		this.useCostcodeMapping = useCostcodeMapping;
	}

	public Integer getIgnorePremiumOt() {
		return ignorePremiumOt;
	}

	public void setIgnorePremiumOt(Integer ignorePremiumOt) {
		this.ignorePremiumOt = ignorePremiumOt;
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

	public Integer getDiskFormatId() {
		return diskFormatId;
	}

	public void setDiskFormatId(Integer diskFormatId) {
		this.diskFormatId = diskFormatId;
	}

	public Integer getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Integer reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public Integer getIsHasOutstandingBalance() {
		return isHasOutstandingBalance;
	}

	public void setIsHasOutstandingBalance(Integer isHasOutstandingBalance) {
		this.isHasOutstandingBalance = isHasOutstandingBalance;
	}

	public Integer getProjectSpecialRuleId() {
		return projectSpecialRuleId;
	}

	public void setProjectSpecialRuleId(Integer projectSpecialRuleId) {
		this.projectSpecialRuleId = projectSpecialRuleId;
	}

	public Integer getIsACHDebitConsolidateToOneTransaction() {
		return isACHDebitConsolidateToOneTransaction;
	}

	public void setIsACHDebitConsolidateToOneTransaction(Integer isACHDebitConsolidateToOneTransaction) {
		this.isACHDebitConsolidateToOneTransaction = isACHDebitConsolidateToOneTransaction;
	}

	public Integer getIsACHDebitSpecialRequirements() {
		return isACHDebitSpecialRequirements;
	}

	public void setIsACHDebitSpecialRequirements(Integer isACHDebitSpecialRequirements) {
		this.isACHDebitSpecialRequirements = isACHDebitSpecialRequirements;
	}

	public String getAchDebitNotes() {
		return achDebitNotes;
	}

	public void setAchDebitNotes(String achDebitNotes) {
		this.achDebitNotes = achDebitNotes;
	}

	public Integer getClientOrgId() {
		return clientOrgId;
	}

	public void setClientOrgId(Integer clientOrgId) {
		this.clientOrgId = clientOrgId;
	}

	public Integer getParentClientOrgId() {
		return parentClientOrgId;
	}

	public void setParentClientOrgId(Integer parentClientOrgId) {
		this.parentClientOrgId = parentClientOrgId;
	}

	public Integer getIsOnboardedToStudioPlus() {
		return isOnboardedToStudioPlus;
	}

	public void setIsOnboardedToStudioPlus(Integer isOnboardedToStudioPlus) {
		this.isOnboardedToStudioPlus = isOnboardedToStudioPlus;
	}
	public Integer getProjectCategoryId() {
		return projectCategoryId;
	}

	public void setProjectCategoryId(Integer projectCategoryId) {
		this.projectCategoryId = projectCategoryId;
	}

	public Integer getIsEnabledForAutomation() {
		return isEnabledForAutomation;
	}

	public void setIsEnabledForAutomation(Integer isEnabledForAutomation) {
		this.isEnabledForAutomation = isEnabledForAutomation;
	}
	public Integer getIsUseNondiscretionaryPaycodes() {
		return isUseNondiscretionaryPaycodes;
	}
	public void setIsUseNondiscretionaryPaycodes(Integer isUseNondiscretionaryPaycodes) {
		this.isUseNondiscretionaryPaycodes = isUseNondiscretionaryPaycodes;
	}

	public Integer getIsPaySheetPerTimecard() {
		return isPaySheetPerTimecard;
	}

	public void setIsPaySheetPerTimecard(Integer isPaySheetPerTimecard) {
		this.isPaySheetPerTimecard = isPaySheetPerTimecard;
	}

	public String getPayPeriodSOW() {
		return payPeriodSOW;
	}

	public void setPayPeriodSOW(String payPeriodSOW) {
		this.payPeriodSOW = payPeriodSOW;
	}

	public Integer getHasPayPeriod() {
		return hasPayPeriod;
	}

	public void setHasPayPeriod(Integer hasPayPeriod) {
		this.hasPayPeriod = hasPayPeriod;
	}

	public Integer getIsStandardTime() {
		return isStandardTime;
	}

	public void setIsStandardTime(Integer isStandardTime) {
		this.isStandardTime = isStandardTime;
	}
}
