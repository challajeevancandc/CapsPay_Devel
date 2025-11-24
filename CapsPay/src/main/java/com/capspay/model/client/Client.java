package com.capspay.model.client;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

/**
 * 
 * @author bpatil
 * 
 */

@Entity
@Table(name = "Cl_Client")
public class Client implements Serializable {

	private static final long serialVersionUID = 7888339999725263381L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Client_Name")
	private String clientName;

	@Column(name = "Tracking_Key_Set_Id")
	private Integer trackingKeySetId;

	@Column(name = "Wcomp_Type_Code")
	private String wcompTypeCode;

	@Column(name = "User_Id_Prefix")
	private String userIdPrefix;

	@Column(name = "Time_Card_Sow")
	private String timeCardSow;

	@Column(name = "Producers_Week_Sow")
	private String producersWeekSow;

	@Column(name = "Client_Coordinator_Email")
	private String clientCoordinatorEmail;

	@Column(name = "Am_Customer_Num")
	private String amCustomerNum;

	@Column(name = "Is_Waive_Mp")
	private Integer waiveMp;

	@Column(name = "Ignore_Premium_Ot")
	private Integer ignorePremiumOt;

	@Column(name = "incl_gold_hrs_in_weekly_gty")
	private Integer inclGoldHrsInWeeklyGty;

	@Column(name = "Is_Calc_Taxes")
	private Integer calcTaxes;

	@Column(name = "Is_Use_Costcode_Mapping")
	private Integer useCostcodeMapping;

	@Column(name = "Is_Allow_Client_Use")
	private Integer allowClientUse;

	@Column(name = "Is_Hide_Gross_From_Project_User")
	private Integer hideGrossFromProjectUser;

	@Column(name = "Start_Of_Producers_Week")
	private String startOfProducersWeek;

	@Column(name = "Start_Of_Work_Period")
	private String startOfWorkPeriod;

	@Column(name = "Is_Unlock_Comm_Occ_Pay_Rates")
	private Integer unlockCommercialOccPayRates;

	@Column(name = "Is_Auto_Timecard_Refresh")
	private Integer isAutoTimecardRefresh;

	@Column(name = "Is_Allow_Employee_Punches")
	private Integer isAllowEmployeePunch;

	@Column(name = "Is_Force_Sui_On_Res")
	private Integer isForceSuiOnRes;

	@Column(name = "Is_Force_Wc_On_Res")
	private Integer isForceWcOnRes;

	@Column(name = "Is_Force_No_Fringe_Calc")
	private Integer isForceNoFringeCalc;

	@Column(name = "Is_No_Billing_Cutoffs")
	private Integer isNoBillingCutoffs;

	@Column(name = "Is_No_Bill_Futa_Cr")
	private Integer isNoBillFutaCr;

	@Column(name = "Is_Send_Check_To_Client")
	private Integer isSendCheckToClient;

	@Column(name = "Check_Stub_Detail")
	private String checkStubDetail;

	@Column(name = "Credit_Terms")
	private String creditTerms;

	@Column(name = "Credit_Limit")
	private String creditLimit;

	@Column(name = "Eor_Id")
	private Integer eorId;

	@Column(name = "Client_Parent_Id")
	private Integer clientParentId;

	@Column(name = "Is_Active")
	private Integer isActive;

	@Column(name = "Report_Group_Id")
	private Integer reportGroupId;

	@Column(name = "Disk_Format_Id")
	private Integer diskFormatId;

	@Column(name = "Cost_Group_Id")
	private Integer costGroupId;

	@Column(name = "Product_Line_Id")
	private Integer productLineId;

	@Column(name = "Wc_Group_Id")
	private Integer wcGroupId;

	@Column(name = "Home_Venue")
	private String homeVenue;

	@Column(name = "External_Client_Id")
	private String externalClientId;

	@Column(name = "External_Client_Id_Len")
	private Integer externalClientIdLen;

	@Column(name = "Client_Billing_Pool_Id")
	private Integer clientBillingPoolId;

	@Column(name = "Max_Invoice_Amt")
	private Double maxInvoiceAmt;

	@Column(name = "Created_On", updatable = false)
	private Date createDate;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Client_R10_Id")
	private Integer clientR10Id;

	@Column(name = "Client_Prod_Id")
	private Integer clientProdId;

	@Column(name = "Is_Wage_Base_Per_Client")
	private Integer wageBasePerClient;

	@Column(name = "Fein_Number")
	private String feinNumber;

	@Column(name = "Is_Sick_Time_Accrual")
	private Integer isSickTimeAccrual;

	@Column(name = "Is_Egnyte")
	private Integer isEgnyte;
	
	@Column(name = "has_outstanding_balance")
	private Integer hasOutstandingBalance;

	@Column(name = "Project_Special_Rule_Id")
	private Integer projectSpecialRuleId;

	@Column(name = "Department_Id")
	private Integer departmentId;

	@Column(name = "Client_Type_Id")
	private Integer clientTypeId;
	
	@Column(name = "CC_ProdCo")
	private Long ccProdCo;

	@Column(name = "ACH_Debit_Consolidate_To_One_Transaction")
	private Integer achDebitConsolidateToOneTransaction;

	@Column(name = "ACH_Debit_Special_Requirements")
	private Integer achDebitSpecialRequirements;

    @Column(name = "ACH_Debit_Notes")
	private String achDebitNotes;

	@Column(name = "is_Negative_Sick_Time_Warning")
	private Integer isNegativeSickTimeWarning;

	@Column(name = "Client_Sick_Time_Pool_Id")
	private Integer clientSickTimePoolId;

	@Column(name = "AKA_Name")
	private String akaName;

	@Column(name = "is_Allow_Special_Character_TK_Values")
	private Integer isAllowSpecialCharacterTKValues;

	@Column(name = "Client_Org_Id")
	private Integer clientOrgId;

	@Column(name = "Parent_Client_Org_Id")
	private Integer parentClientOrgId;
	@Column(name = "Has_Pay_Period")
	private Integer hasPayPeriod;
	
	@Column(name = "Pay_Period_SOW")
	private String payPeriodSOW;
	
	@Column(name = "Pay_Period_Start_Date")
	private String payPeriodStartDate;
	
	@Column(name = "Is_AICP_Member")
	private Integer isAICPMember;

	@Column(name = "External_Id")
	private Integer externalId;

	@Column(name = "Is_Studio_Plus_Folder_Created")
	private Integer isOnboardedToStudioPlus;

	@Column(name = "Is_Self_Insured")
	private Integer isSelfInsured;
	
	@Column(name = "Original_Setup_Date")
	private String originalSetupDate;
	
	@Column(name = "Is_Volume_Based_Rebate")
	private Integer isVolumeBasedRebate;
	
	@Column(name = "Is_Auto_Send_Invoice")
	private Integer isAutoSendInvoice;
	
	@Column(name = "Auto_Invoice_Report_Group_Id")
	private Integer autoInvoiceReportGroupId;
	
	@Column(name = "Is_Ot_Across_Projects")
	private Integer isOtAcrossProjects;
	
	@Column(name = "Is_Enabled_For_Automation")
	private Integer isEnabledForAutomation;
	
	@Column(name = "Project_Category_Id")
	private Integer projectCategoryId;
	
	@Column(name = "Is_AICP_401K")
	private Integer  isAicp401k;

	@Column(name = "Is_Use_Nondiscretionary_Paycodes")
	private Integer isUseNondiscretionaryPaycodes;


	@Column(name = "Is_Pay_Sheet_Per_Timecard")
	private Integer isPaySheetPerTimecard;

	@Column(name = "Is_Standard_Time")
	private Integer isStandardTime;

	@Column(name = "Is_111_Line_Producer_OT_Approved")
	private Integer is111LineProducerOtApproved;

	@Column(name = "Is_111_MP_Approved")
	private Integer is111MpApproved;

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

	public void setUnlockCommercialOccPayRates(Integer unlockCommercialOccPayRates) {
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

	public Double getMaxInvoiceAmt() {
		return maxInvoiceAmt;
	}

	public void setMaxInvoiceAmt(Double maxInvoiceAmt) {
		this.maxInvoiceAmt = maxInvoiceAmt;
	}

	public Date getCreateDate() {
		return createDate;
	}

	public void setCreateDate(Date createDate) {
		this.createDate = createDate;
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

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getClientR10Id() {
		return clientR10Id;
	}

	public void setClientR10Id(Integer clientR10Id) {
		this.clientR10Id = clientR10Id;
	}

	public Integer getClientProdId() {
		return clientProdId;
	}

	public void setClientProdId(Integer clientProdId) {
		this.clientProdId = clientProdId;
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

	public Integer getIsEgnyte() {
		return isEgnyte;
	}

	public void setIsEgnyte(Integer isEgnyte) {
		this.isEgnyte = isEgnyte;
	}

	public Integer getHasOutstandingBalance() {
		return hasOutstandingBalance;
	}

	public void setHasOutstandingBalance(Integer hasOutstandingBalance) {
		this.hasOutstandingBalance = hasOutstandingBalance;
	}

	public Integer getProjectSpecialRuleId() {
		return projectSpecialRuleId;
	}

	public void setProjectSpecialRuleId(Integer projectSpecialRuleId) {
		this.projectSpecialRuleId = projectSpecialRuleId;
	}

	public Integer getDepartmentId() {
		return departmentId;
	}

	public void setDepartmentId(Integer departmentId) {
		this.departmentId = departmentId;
	}

	public Integer getClientTypeId() {
		return clientTypeId;
	}

	public void setClientTypeId(Integer clientTypeId) {
		this.clientTypeId = clientTypeId;
	}

	public Long getCcProdCo() {
		return ccProdCo;
	}

	public void setCcProdCo(Long ccProdCo) {
		this.ccProdCo = ccProdCo;
	}

	public Integer getAchDebitConsolidateToOneTransaction() {
		return achDebitConsolidateToOneTransaction;
	}

	public void setAchDebitConsolidateToOneTransaction(Integer achDebitConsolidateToOneTransaction) {
		this.achDebitConsolidateToOneTransaction = achDebitConsolidateToOneTransaction;
	}

	public Integer getAchDebitSpecialRequirements() {
		return achDebitSpecialRequirements;
	}

	public void setAchDebitSpecialRequirements(Integer achDebitSpecialRequirements) {
		this.achDebitSpecialRequirements = achDebitSpecialRequirements;
	}

	public String getAchDebitNotes() {
		return achDebitNotes;
	}

	public void setAchDebitNotes(String achDebitNotes) {
		this.achDebitNotes = achDebitNotes;
	}

	public Integer getIsNegativeSickTimeWarning() {
		return isNegativeSickTimeWarning;
	}

	public void setIsNegativeSickTimeWarning(Integer isNegativeSickTimeWarning) {
		this.isNegativeSickTimeWarning = isNegativeSickTimeWarning;
	}

	public Integer getClientSickTimePoolId() {
		return clientSickTimePoolId;
	}

	public void setClientSickTimePoolId(Integer clientSickTimePoolId) {
		this.clientSickTimePoolId = clientSickTimePoolId;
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

	public Integer getExternalId() {
		return externalId;
	}

	public void setExternalId(Integer externalId) {
		this.externalId = externalId;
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


	public Integer getIsPaySheetPerTimecard() {
		return isPaySheetPerTimecard;
	}

	public void setIsPaySheetPerTimecard(Integer isPaySheetPerTimecard) {
		this.isPaySheetPerTimecard = isPaySheetPerTimecard;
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
