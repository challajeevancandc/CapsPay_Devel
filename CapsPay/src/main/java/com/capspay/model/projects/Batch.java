package com.capspay.model.projects;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Pa_Batch")
public class Batch implements Serializable {

	private static final long serialVersionUID = -6757690168730572503L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Batch_Id")
	private Long batchId;

	@Column(name = "Project_Id")
	private Integer projectId;
	
	@Column(name = "Office_Id")
	private Integer officeId;
	
	@Column(name = "Invoice_Office_Id")
	private Integer officeInvoiceId;
	
	@Column(name = "Location_Id")
	private Integer locationId;
	
	@Column(name = "Project_Location_Id")
	private Integer projectLocationId;
	
	@Column(name = "Client_Prod_Job_Num_Id")
	private Integer clientProductionJobNumberId;
	
	@Column(name = "Invoice_Id", nullable = true)
	private Long invoiceId;
	
	/*@Column(name = "idInvoice_group")
	private Integer invoiceGroupId;*/

	@Column(name = "Signatory_Number")
	private String signatoryNumber;
	
	@Column(name = "Signatory_Account")
	private String signatoryAccount;
	
	@Column(name = "Batch_Type")
	private String batchType;
	
	@Column(name = "Batch_Description")
	private String batchDescription;
	
	@Column(name = "Batch_Status")
	private String batchStatus;
	
	@Column(name = "Pre_Consol_Status")
	private String preConsoleStatus;

	@Column(name = "Pay_Date")
	private String payDate;

	@Column(name = "Due_Date")
	private String dueDate;

	@Column(name = "Work_Start_Date")
	private String workStartDate;
	
	@Column(name = "Is_Use_French_Hours")
	private Integer isUseFrenchHours;
	
	@Column(name = "Is_Allow_Walking_Meals")
	private Integer isAllowWalkingMeals;
	
	@Column(name = "Is_Waive_Mp")
	private Integer isWaiveMp;
	
	@Column(name = "Is_Ignore_Premium_Ot")
	private Integer isIgnorePremiumOT;
	
	@Column(name = "Is_Allow_Premium_Ot")
	private Integer isAllowPremiumOT;
	
	@Column(name = "Is_Travel_At_Ot_Prem_Rate")
	private Integer isTravelAtOTPremRate;
	
	@Column(name = "Is_Ignore_Producers_Week")
	private Integer isIgnoreProducersWeek;

	@Column(name = "Am_Transaction_Num")
	private String amTransactionNumber;
	
	@Column(name = "French_Hours_Day_1")
	private String frenchHoursDay1;

	@Column(name = "French_Hours_Day_2")
	private String frenchHoursDay2;

	@Column(name = "French_Hours_Day_3")
	private String frenchHoursDay3;

	@Column(name = "French_Hours_Day_4")
	private String frenchHoursDay4;

	@Column(name = "French_Hours_Day_5")
	private String frenchHoursDay5;

	@Column(name = "French_Hours_Day_6")
	private String frenchHoursDay6;

	@Column(name = "French_Hours_Day_7")
	private String frenchHoursDay7;

	@Column(name = "Project_Special_Rule_Id")
	private Integer projectSpecialRuleId;

	@Column(name = "Is_Suppress_Reg_Pay")
	private Integer isSuppressRegPay;

	@Column(name = "Default_Work_Zone")
	private String defaultWorkZone;

	@Column(name = "Is_Default_On_Prod")
	private Integer isDefaultOnProd;

	@Column(name = "Process_Status")
	private String processStatus;

	@Column(name = "Check_Memo")
	private String checkMemo;

	@Column(name = "Check_Pay_Period_Override")
	private String checkPayPeriodOverride;

	@Column(name = "Is_Internal_Use")
	private Integer isInternalUse;

	@Column(name = "Is_Rxd_From_Client")
	private Integer isRxdFromClient;

	@Column(name = "Is_Etc_Batch")
	private Integer isEtcBatch;

	@Column(name = "Is_Reviewed")
	private Integer isReviewed;

	@Column(name = "Is_Cfwt_Exempt")
	private Integer isCfwtExempt;
	
	@Column(name = "Source")
	private String source;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Created_By", updatable = false)
	private Integer createdUser;
	
	@Column(name = "Submitted_Date_Time")
	private String submittedDate;
	
	@Column(name = "Arrival_Date_Time")
	private String arrivalDate;
	
	@Column(name = "Payroll_Soruce_Id")
	private Integer payrollSourceId;
	
	@Column(name = "Is_Do_Not_Display_Checks")
	private Integer isDoNotDisplayChecks;
	
	@Column(name = "ECAD")
	private String eCAD;
	
	@Column(name = "Is_Live_Checks_Only")
	private Integer liveChecksOnly;
	
	@Column(name = "Arrival_Time")
	private String arrivalTime;
	
	@Column(name= "Payroll_Input_Id")
	private Long payrollInputId;

	@Column(name = "Report_Group_Id")
	private Integer reportGroupId;

	@Column(name = "Work_End_Date")
	private String workEndDate;

	@Column(name = "Is_Exclude_Weekends")
	private Integer isExcludeWeekends;

	@Column(name = "Is_Combine_To_One_Line")
	private Integer isCombineToOneLine;


	@Column(name = "Is_Pay_Sheet_Per_Timecard")
	private Integer isPaySheetPerTimecard;

	@Column(name = "Arrival_Method_Id")
	private Integer arrivalMethodId;

	@Column(name = "Check_Print_Date")
	private String checkPrintDate;

	@Column(name = "Direct_Deposit_Date")
	private String directDepositDate;

	@Column(name = "Tax_Frequency")
	private String taxFrequency;

	@Column(name = "Client_Requested_CheckPrint_Date")
	private String clientReqCheckPrintedDate;

	@Column(name = "Is_Standard_Time")
	private Integer isStandardTime;

    @Column(name = "Estimated_Gross")
    private BigDecimal estimatedGross;

    @Column(name = "Expected_Timecard_Count")
    private Integer expectedTimecardCount;

	@Column(name = "Is_111_Line_Producer_OT_Approved")
	private Integer is111LineProducerOtApproved;

	@Column(name = "Is_111_MP_Approved")
	private Integer is111MpApproved;

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}

	public Integer getOfficeInvoiceId() {
		return officeInvoiceId;
	}

	public void setOfficeInvoiceId(Integer officeInvoiceId) {
		this.officeInvoiceId = officeInvoiceId;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public Integer getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public Integer getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
	}

	public Long getInvoiceId() {
		return invoiceId;
	}

	public void setInvoiceId(Long invoiceId) {
		this.invoiceId = invoiceId;
	}

	public String getSignatoryNumber() {
		return signatoryNumber;
	}

	public void setSignatoryNumber(String signatoryNumber) {
		this.signatoryNumber = signatoryNumber;
	}

	public String getSignatoryAccount() {
		return signatoryAccount;
	}

	public void setSignatoryAccount(String signatoryAccount) {
		this.signatoryAccount = signatoryAccount;
	}

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
	}

	public String getBatchDescription() {
		return batchDescription;
	}

	public void setBatchDescription(String batchDescription) {
		this.batchDescription = batchDescription;
	}

	public String getBatchStatus() {
		return batchStatus;
	}

	public void setBatchStatus(String batchStatus) {
		this.batchStatus = batchStatus;
	}

	public String getPreConsoleStatus() {
		return preConsoleStatus;
	}

	public void setPreConsoleStatus(String preConsoleStatus) {
		this.preConsoleStatus = preConsoleStatus;
	}

	public String getPayDate() {
		return payDate;
	}

	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}

	public String getDueDate() {
		return dueDate;
	}

	public void setDueDate(String dueDate) {
		this.dueDate = dueDate;
	}

	public String getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}

	public Integer getIsUseFrenchHours() {
		return isUseFrenchHours;
	}

	public void setIsUseFrenchHours(Integer isUseFrenchHours) {
		this.isUseFrenchHours = isUseFrenchHours;
	}

	public Integer getIsAllowWalkingMeals() {
		return isAllowWalkingMeals;
	}

	public void setIsAllowWalkingMeals(Integer isAllowWalkingMeals) {
		this.isAllowWalkingMeals = isAllowWalkingMeals;
	}

	public Integer getIsWaiveMp() {
		return isWaiveMp;
	}

	public void setIsWaiveMp(Integer isWaiveMp) {
		this.isWaiveMp = isWaiveMp;
	}

	public Integer getIsIgnorePremiumOT() {
		return isIgnorePremiumOT;
	}

	public void setIsIgnorePremiumOT(Integer isIgnorePremiumOT) {
		this.isIgnorePremiumOT = isIgnorePremiumOT;
	}

	public Integer getIsAllowPremiumOT() {
		return isAllowPremiumOT;
	}

	public void setIsAllowPremiumOT(Integer isAllowPremiumOT) {
		this.isAllowPremiumOT = isAllowPremiumOT;
	}

	public Integer getIsTravelAtOTPremRate() {
		return isTravelAtOTPremRate;
	}

	public void setIsTravelAtOTPremRate(Integer isTravelAtOTPremRate) {
		this.isTravelAtOTPremRate = isTravelAtOTPremRate;
	}

	public Integer getIsIgnoreProducersWeek() {
		return isIgnoreProducersWeek;
	}

	public void setIsIgnoreProducersWeek(Integer isIgnoreProducersWeek) {
		this.isIgnoreProducersWeek = isIgnoreProducersWeek;
	}

	public String getAmTransactionNumber() {
		return amTransactionNumber;
	}

	public void setAmTransactionNumber(String amTransactionNumber) {
		this.amTransactionNumber = amTransactionNumber;
	}

	public String getFrenchHoursDay1() {
		return frenchHoursDay1;
	}

	public void setFrenchHoursDay1(String frenchHoursDay1) {
		this.frenchHoursDay1 = frenchHoursDay1;
	}

	public String getFrenchHoursDay2() {
		return frenchHoursDay2;
	}

	public void setFrenchHoursDay2(String frenchHoursDay2) {
		this.frenchHoursDay2 = frenchHoursDay2;
	}

	public String getFrenchHoursDay3() {
		return frenchHoursDay3;
	}

	public void setFrenchHoursDay3(String frenchHoursDay3) {
		this.frenchHoursDay3 = frenchHoursDay3;
	}

	public String getFrenchHoursDay4() {
		return frenchHoursDay4;
	}

	public void setFrenchHoursDay4(String frenchHoursDay4) {
		this.frenchHoursDay4 = frenchHoursDay4;
	}

	public String getFrenchHoursDay5() {
		return frenchHoursDay5;
	}

	public void setFrenchHoursDay5(String frenchHoursDay5) {
		this.frenchHoursDay5 = frenchHoursDay5;
	}

	public String getFrenchHoursDay6() {
		return frenchHoursDay6;
	}

	public void setFrenchHoursDay6(String frenchHoursDay6) {
		this.frenchHoursDay6 = frenchHoursDay6;
	}

	public String getFrenchHoursDay7() {
		return frenchHoursDay7;
	}

	public void setFrenchHoursDay7(String frenchHoursDay7) {
		this.frenchHoursDay7 = frenchHoursDay7;
	}

	public Integer getProjectSpecialRuleId() {
		return projectSpecialRuleId;
	}

	public void setProjectSpecialRuleId(Integer projectSpecialRuleId) {
		this.projectSpecialRuleId = projectSpecialRuleId;
	}

	public Integer getIsSuppressRegPay() {
		return isSuppressRegPay;
	}

	public void setIsSuppressRegPay(Integer isSuppressRegPay) {
		this.isSuppressRegPay = isSuppressRegPay;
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

	public String getProcessStatus() {
		return processStatus;
	}

	public void setProcessStatus(String processStatus) {
		this.processStatus = processStatus;
	}

	public String getCheckMemo() {
		return checkMemo;
	}

	public void setCheckMemo(String checkMemo) {
		this.checkMemo = checkMemo;
	}

	public String getCheckPayPeriodOverride() {
		return checkPayPeriodOverride;
	}

	public void setCheckPayPeriodOverride(String checkPayPeriodOverride) {
		this.checkPayPeriodOverride = checkPayPeriodOverride;
	}

	public Integer getIsInternalUse() {
		return isInternalUse;
	}

	public void setIsInternalUse(Integer isInternalUse) {
		this.isInternalUse = isInternalUse;
	}

	public Integer getIsRxdFromClient() {
		return isRxdFromClient;
	}

	public void setIsRxdFromClient(Integer isRxdFromClient) {
		this.isRxdFromClient = isRxdFromClient;
	}

	public Integer getIsEtcBatch() {
		return isEtcBatch;
	}

	public void setIsEtcBatch(Integer isEtcBatch) {
		this.isEtcBatch = isEtcBatch;
	}

	public Integer getIsReviewed() {
		return isReviewed;
	}

	public void setIsReviewed(Integer isReviewed) {
		this.isReviewed = isReviewed;
	}

	public Integer getIsCfwtExempt() {
		return isCfwtExempt;
	}

	public void setIsCfwtExempt(Integer isCfwtExempt) {
		this.isCfwtExempt = isCfwtExempt;
	}

	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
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

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	
	public String getSubmittedDate() {
		return submittedDate;
	}

	public void setSubmittedDate(String submittedDate) {
		this.submittedDate = submittedDate;
	}

	public String getArrivalDate() {
		return arrivalDate;
	}

	public void setArrivalDate(String arrivalDate) {
		this.arrivalDate = arrivalDate;
	}

	public Integer getCreatedUser() {
		return createdUser;
	}

	public void setCreatedUser(Integer createdUser) {
		this.createdUser = createdUser;
	}

	public Integer getPayrollSourceId() {
		return payrollSourceId;
	}

	public void setPayrollSourceId(Integer payrollSourceId) {
		this.payrollSourceId = payrollSourceId;
	}

	public Integer getisDoNotDisplayChecks() {
		return isDoNotDisplayChecks;
	}

	public void setisDoNotDisplayChecks(Integer isDoNotDisplayChecks) {
		this.isDoNotDisplayChecks = isDoNotDisplayChecks;
	}

	public String geteCAD() {
		return eCAD;
	}

	public void seteCAD(String eCAD) {
		this.eCAD = eCAD;
	}

	public Integer getLiveChecksOnly() {
		return liveChecksOnly;
	}

	public void setLiveChecksOnly(Integer liveChecksOnly) {
		this.liveChecksOnly = liveChecksOnly;
	}

	public String getArrivalTime() {
		return arrivalTime;
	}

	public void setArrivalTime(String arrivalTime) {
		this.arrivalTime = arrivalTime;
	}
	
	public Long getPayrollInputId() {
		return payrollInputId;
	}

	public void setPayrollInputId(Long payrollInputId) {
		this.payrollInputId = payrollInputId;
	}

	public Integer getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Integer reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public String getWorkEndDate() {
		return workEndDate;
	}

	public void setWorkEndDate(String workEndDate) {
		this.workEndDate = workEndDate;
	}

	public Integer getIsExcludeWeekends() {
		return isExcludeWeekends;
	}

	public void setIsExcludeWeekends(Integer isExcludeWeekends) {
		this.isExcludeWeekends = isExcludeWeekends;
	}

	public Integer getIsCombineToOneLine() {
		return isCombineToOneLine;
	}

	public void setIsCombineToOneLine(Integer isCombineToOneLine) {
		this.isCombineToOneLine = isCombineToOneLine;
	}


	public Integer getIsPaySheetPerTimecard() {
		return isPaySheetPerTimecard;
	}

	public void setIsPaySheetPerTimecard(Integer isPaySheetPerTimecard) {
		this.isPaySheetPerTimecard = isPaySheetPerTimecard;
	}

	public Integer getArrivalMethodId() {
		return arrivalMethodId;
	}

	public void setArrivalMethodId(Integer arrivalMethodId) {
		this.arrivalMethodId = arrivalMethodId;
	}

	public String getCheckPrintDate() {
		return checkPrintDate;
	}

	public void setCheckPrintDate(String checkPrintDate) {
		this.checkPrintDate = checkPrintDate;
	}

	public String getDirectDepositDate() {
		return directDepositDate;
	}

	public void setDirectDepositDate(String directDepositDate) {
		this.directDepositDate = directDepositDate;
	}

	public String getTaxFrequency() {
		return taxFrequency;
	}

	public void setTaxFrequency(String taxFrequency) {
		this.taxFrequency = taxFrequency;
	}

	public String getClientReqCheckPrintedDate() {
		return clientReqCheckPrintedDate;
	}

	public void setClientReqCheckPrintedDate(String clientReqCheckPrintedDate) {
		this.clientReqCheckPrintedDate = clientReqCheckPrintedDate;
	}

	public Integer getIsStandardTime() {
		return isStandardTime;
	}

	public void setIsStandardTime(Integer isStandardTime) {
		this.isStandardTime = isStandardTime;
	}

    public BigDecimal getEstimatedGross() {
        return estimatedGross;
    }
    public void setEstimatedGross(BigDecimal estimatedGross) {
        this.estimatedGross = estimatedGross;
    }
    public Integer getExpectedTimecardCount() {
        return expectedTimecardCount;
    }
    public void setExpectedTimecardCount(Integer expectedTimecardCount) {
        this.expectedTimecardCount = expectedTimecardCount;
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
