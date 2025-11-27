package com.capspay.dto.projects;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

/**
 * Batch dto
 * 
 * @author kshahu
 * 
 */

public class BatchDto implements Serializable {

	private static final long serialVersionUID = 6678396104751469654L;

	private Long batchId;
	private Integer projectId;
	private Integer clientId;
	private Integer officeId;
	private Integer officeInvoiceId;
	private Integer locationId;
	private Integer projectLocationId;
	private Integer clientProductionJobNumberId;
	private Integer invoiceId;
	private String source;
	// private Integer invoiceGroupId;
	private String signatoryNumber;
	private String signatoryAccount;
	private String batchType;
	private String batchDescription;
	private String batchStatus;
	private String preConsoleStatus;
	private String payDate;
	private String dueDate;
	private String workStartDate;
	private Integer isUseFrenchHours;
	private Integer isAllowWalkingMeals;
	private Integer isWaiveMp;
	private Integer isIgnorePremiumOT;
	private Integer isAllowPremiumOT;
	private Integer isTravelAtOTPremRate;
	private Integer isIgnoreProducersWeek;
	private String amTransactionNumber;
	private String frenchHoursDay1;
	private String frenchHoursDay2;
	private String frenchHoursDay3;
	private String frenchHoursDay4;
	private String frenchHoursDay5;
	private String frenchHoursDay6;
	private String frenchHoursDay7;
	private Integer projectSpecialRuleId;
	private String projectSpecialRule;
	private Integer isSuppressRegPay;
	private String defaultWorkZone;
	private Integer isDefaultOnProd;
	private String processStatus;
	private String checkMemo;
	private String checkPayPeriodOverride;
	private Integer isInternalUse;
	private Integer isRxdFromClient;
	private Integer isEtcBatch;
	private Integer isReviewed;
	private Integer isCfwtExempt;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Date createDatetime;
	private Integer updateUser;
	private Integer createdUser;
	private String userId;
	private String createdBy;

	private String officeAbbreviation;
	private String projectName;
	private Integer numCards;
	private String notes;
	private String checkNumbersAssigned;
	private String checksPrinted;
	private String sentToAccounting;
	private Integer isAdjustment;
	private String submittedDate;
	private String arrivalDate;

	private List<BatchDefaultDto> batchDefaultDtoList;

	private Boolean isCopyCommand = false;
	private Long batchIdTo;
	private String comboDesc;
	private String message;
	private Integer payrollSourceId;
	private String payrollSource;
	private Integer isDoNotDisplayChecks;
	private String eCAD;
	private Integer isErrored;
	private Integer liveChecksOnly;
	private Integer isDueDateNull;
	private String arrivalTime;
	private String errorMessage;
	private Long payrollInputId;
	private Integer isTimecardReview;
	private Integer enableTCReviewLog;
	private Integer enableUploadButton;
	private String clientType;
	private Integer isExternalUser;
	private String warnings;
	private Integer reportGroupId;
	private Date workEndDate;
	private Integer isExcludeWeekends;
	private Integer isCombinedToOneLine;
	private Integer isPaySheetPerTimecard;
	private Integer invoiceNum;

	private Integer arrivalMethodId;
	private String firstEarnedDate;
	private String lastEarnedDate;
	private String fileName;
	private String fileFormat;
	private String workSheetName;
	private String checkPrintDate;
	private String email;
	private String fileReferenceId;
	private String arrivalMethod;
	private String directDepositDate;
	private String taxFrequency;
	private String clientReqCheckPrintedDate;
	private int updateTaxFrequenciesForTimecards;

	private Integer isStandardTime;
    private BigDecimal estimatedGross = BigDecimal.ZERO;
    private Integer expectedTimecardCount = 0;

	private Integer is111LineProducerOtApproved;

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

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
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

	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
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

	public Integer getInvoiceId() {
		return invoiceId;
	}

	public void setInvoiceId(Integer invoiceId) {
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

	public String getProjectSpecialRule() {
		return projectSpecialRule;
	}

	public void setProjectSpecialRule(String projectSpecialRule) {
		this.projectSpecialRule = projectSpecialRule;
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

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getOfficeAbbreviation() {
		return officeAbbreviation;
	}

	public void setOfficeAbbreviation(String officeAbbreviation) {
		this.officeAbbreviation = officeAbbreviation;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public Integer getNumCards() {
		return numCards;
	}

	public void setNumCards(Integer numCards) {
		this.numCards = numCards;
	}

	public String getNotes() {
		return notes;
	}

	public void setNotes(String notes) {
		this.notes = notes;
	}

	public String getCheckNumbersAssigned() {
		return checkNumbersAssigned;
	}

	public void setCheckNumbersAssigned(String checkNumbersAssigned) {
		this.checkNumbersAssigned = checkNumbersAssigned;
	}

	public String getChecksPrinted() {
		return checksPrinted;
	}

	public void setChecksPrinted(String checksPrinted) {
		this.checksPrinted = checksPrinted;
	}

	public String getSentToAccounting() {
		return sentToAccounting;
	}

	public void setSentToAccounting(String sentToAccounting) {
		this.sentToAccounting = sentToAccounting;
	}

	public Integer getIsAdjustment() {
		return isAdjustment;
	}

	public void setIsAdjustment(Integer isAdjustment) {
		this.isAdjustment = isAdjustment;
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
	
	public List<BatchDefaultDto> getBatchDefaultDtoList() {
		return batchDefaultDtoList;
	}

	public void setBatchDefaultDtoList(List<BatchDefaultDto> batchDefaultDtoList) {
		this.batchDefaultDtoList = batchDefaultDtoList;
	}

	public Boolean getIsCopyCommand() {
		return isCopyCommand;
	}

	public void setIsCopyCommand(Boolean isCopyCommand) {
		this.isCopyCommand = isCopyCommand;
	}

	public Long getBatchIdTo() {
		return batchIdTo;
	}

	public void setBatchIdTo(Long batchIdTo) {
		this.batchIdTo = batchIdTo;
	}

	public String getComboDesc() {
		return comboDesc;
	}

	public void setComboDesc(String comboDesc) {
		this.comboDesc = comboDesc;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public Integer getCreatedUser() {
		return createdUser;
	}

	public void setCreatedUser(Integer createdUser) {
		this.createdUser = createdUser;
	}

	public String getCreatedBy() {
		return createdBy;
	}

	public void setCreatedBy(String createdBy) {
		this.createdBy = createdBy;
	}

	public Integer getPayrollSourceId() {
		return payrollSourceId;
	}

	public void setPayrollSourceId(Integer payrollSourceId) {
		this.payrollSourceId = payrollSourceId;
	}

	public String getPayrollSource() {
		return payrollSource;
	}

	public void setPayrollSource(String payrollSource) {
		this.payrollSource = payrollSource;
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

	public Integer getIsErrored() {
		return isErrored;
	}

	public void setIsErrored(Integer isErrored) {
		this.isErrored = isErrored;
	}

	public Integer getLiveChecksOnly() {
		return liveChecksOnly;
	}

	public void setLiveChecksOnly(Integer liveChecksOnly) {
		this.liveChecksOnly = liveChecksOnly;
	}

	public Integer getIsDueDateNull() {
		return isDueDateNull;
	}

	public void setIsDueDateNull(Integer isDueDateNull) {
		this.isDueDateNull = isDueDateNull;
	}

	public String getArrivalTime() {
		return arrivalTime;
	}

	public void setArrivalTime(String arrivalTime) {
		this.arrivalTime = arrivalTime;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}

	public Long getPayrollInputId() {
		return payrollInputId;
	}

	public void setPayrollInputId(Long payrollInputId) {
		this.payrollInputId = payrollInputId;
	}

	public Integer getIsTimecardReview() {
		return isTimecardReview;
	}

	public void setIsTimecardReview(Integer isTimecardReview) {
		this.isTimecardReview = isTimecardReview;
	}

	public Integer getEnableTCReviewLog() {
		return enableTCReviewLog;
	}

	public void setEnableTCReviewLog(Integer enableTCReviewLog) {
		this.enableTCReviewLog = enableTCReviewLog;
	}

	public Integer getEnableUploadButton() {
		return enableUploadButton;
	}

	public void setEnableUploadButton(Integer enableUploadButton) {
		this.enableUploadButton = enableUploadButton;
	}

	public String getClientType() {
		return clientType;
	}

	public void setClientType(String clientType) {
		this.clientType = clientType;
	}

	public Integer getIsExternalUser() {
		return isExternalUser;
	}

	public void setIsExternalUser(Integer isExternalUser) {
		this.isExternalUser = isExternalUser;
	}

	public String getWarnings() {
		return warnings;
	}

	public void setWarnings(String warnings) {
		this.warnings = warnings;
	}

	public Integer getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Integer reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public Date getWorkEndDate() {
		return workEndDate;
	}

	public void setWorkEndDate(Date workEndDate) {
		this.workEndDate = workEndDate;
	}

	public Integer getIsExcludeWeekends() {
		return isExcludeWeekends;
	}

	public void setIsExludeWeekend(Integer isExcludeWeekends) {
		this.isExcludeWeekends = isExcludeWeekends;
	}

	public Integer getIsCombinedToOneLine() {
		return isCombinedToOneLine;
	}

	public void setIsCombinedToOneLine(Integer isCombinedToOneLine) {
		this.isCombinedToOneLine = isCombinedToOneLine;
	}

	public Integer getIsPaySheetPerTimecard() {
		return isPaySheetPerTimecard;
	}

	public void setIsPaySheetPerTimecard(Integer isPaySheetPerTimecard) {
		this.isPaySheetPerTimecard = isPaySheetPerTimecard;
	}

	public Integer getInvoiceNum() {
		return invoiceNum;
	}

	public void setInvoiceNum(Integer invoiceNum) {
		this.invoiceNum = invoiceNum;
	}

	public Integer getArrivalMethodId() {
		return arrivalMethodId;
	}

	public void setArrivalMethodId(Integer arrivalMethodId) {
		this.arrivalMethodId = arrivalMethodId;
	}

	public String getFirstEarnedDate() {
		return firstEarnedDate;
	}

	public void setFirstEarnedDate(String firstEarnedDate) {
		this.firstEarnedDate = firstEarnedDate;
	}

	public String getLastEarnedDate() {
		return lastEarnedDate;
	}

	public void setLastEarnedDate(String lastEarnedDate) {
		this.lastEarnedDate = lastEarnedDate;
	}

	public String getFileName() {
		return fileName;
	}

	public void setFileName(String fileName) {
		this.fileName = fileName;
	}

	public String getFileFormat() {
		return fileFormat;
	}

	public void setFileFormat(String fileFormat) {
		this.fileFormat = fileFormat;
	}

	public String getWorkSheetName() {
		return workSheetName;
	}

	public void setWorkSheetName(String workSheetName) {
		this.workSheetName = workSheetName;
	}

	public String getCheckPrintDate() {
		return checkPrintDate;
	}

	public void setCheckPrintDate(String checkPrintDate) {
		this.checkPrintDate = checkPrintDate;
	}

	public String getEmail() {
		return email;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public String getFileReferenceId() {
		return fileReferenceId;
	}

	public void setFileReferenceId(String fileReferenceId) {
		this.fileReferenceId = fileReferenceId;
	}

	public String getArrivalMethod() {
		return arrivalMethod;
	}

	public void setArrivalMethod(String arrivalMethod) {
		this.arrivalMethod = arrivalMethod;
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

	public int getUpdateTaxFrequenciesForTimecards() {
		return updateTaxFrequenciesForTimecards;
	}

	public void setUpdateTaxFrequenciesForTimecards(int updateTaxFrequenciesForTimecards) {
		this.updateTaxFrequenciesForTimecards = updateTaxFrequenciesForTimecards;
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
