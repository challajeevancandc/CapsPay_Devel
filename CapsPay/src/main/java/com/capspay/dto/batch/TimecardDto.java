package com.capspay.dto.batch;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class TimecardDto implements Serializable {

	private static final long serialVersionUID = 1117868337758445900L;

	private Long timecardHeaderId;
	private Long batchId;
	private String lastName;
	private String firstName;
	private String ssn;
	private Date startOfWeek;
	private String occupationCode;
	private String jobTitle;
	private BigDecimal totalGross;
	private BigDecimal estimatedGross;
	private String timecardType;
	private String previousTimecardType;
	private Integer projectEmployeeId;
	private Integer clientEmployeeId;
	private Integer occupationId;
	private Integer deleted;
	private Long updateUser;
	private Integer isFlagged;
	private String checkMemo;
	private Long batchAdjustedFrom;
	private Long batchAdjustedTo;
	private Integer notes;
	private Integer eorEmployeeId;
	private String payFrequency;
	private String workPeriod;
	private String adjustmentType;
	private String voidType;
	private String unions;
	private Integer updateCount;

	private Integer timecardCount;
	private BigDecimal batchTotalGross;
	private BigDecimal batchTotalEstimatedGross;
	private Integer batchFlaggedCount;
	private Integer batchErrorCount;

	private String batchStatus;
	private String processStatus;
	private Date dueDate;
	private Date createdDate;
	private String batchType;
	private Integer isChecksPrinted;
	private Integer reportAuditId;
	private Integer officeId;
	private Integer officeInvoiceId;
	private Integer isEtcBatch;
	private Integer isReviewed;
	private Long invoiceGroupId;
	private Integer isScaleRateExists;
	private String effectiveScaleRateMessage;
	private String errorMessage;
	private Integer offsetRecordCount;

	private Integer isAutoTimeCardRefresh;
	private Integer isUnlockCommonOccupationPayRates;
	private String workLocation;
	private Integer isPensionAdjustment;
	private Integer isDoNotReCalculateEmployerTaxes;
	private Integer isDoNotReCalculateEmployeeTaxes;
	private Integer isDoNotReCalculateWorkersComp;
	private Integer isDoNotReCalculateHandlingFees;
	// #7321 changes
	private Integer isReduceFWT;
	private Integer isReduceSWT;
	private Integer isResidentAddress;
	private Integer isFederalStateW4s;
	private Integer isRefundOriginalHF;
	private Integer isForceMTFRefund;
	private Integer isForceGarnRefund;
	private String  adjustmentReason;
	private Integer isErrored; 
	private Integer payrollSourceId;
	private BigDecimal paidGross;
	private Integer isBatchDefault;

	private String timecardStatus;
	private String corpName;

	private String eorStatus;

	private String timecardPayrollSource;

	private Integer clientEmployeeAlternateID;

	private String  importFileReference;

	private Integer batchWarningCount;
	private Integer isTimecardWarnings;
    private BigDecimal expectedTimecardGross = BigDecimal.ZERO;
    private Integer expectedTimecardCount = 0;
    private Integer errorsCount;
    private Integer warningsCount;

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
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

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public Date getStartOfWeek() {
		return startOfWeek;
	}

	public void setStartOfWeek(Date startOfWeek) {
		this.startOfWeek = startOfWeek;
	}

	public String getOccupationCode() {
		return occupationCode;
	}

	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public String getJobTitle() {
		return jobTitle;
	}

	public void setJobTitle(String jobTitle) {
		this.jobTitle = jobTitle;
	}

	public BigDecimal getTotalGross() {
		return totalGross;
	}

	public void setTotalGross(BigDecimal totalGross) {
		this.totalGross = totalGross;
	}

	public BigDecimal getEstimatedGross() {
		return estimatedGross;
	}

	public void setEstimatedGross(BigDecimal estimatedGross) {
		this.estimatedGross = estimatedGross;
	}

	public String getTimecardType() {
		return timecardType;
	}

	public void setTimecardType(String timecardType) {
		this.timecardType = timecardType;
	}

	public String getPreviousTimecardType() {
		return previousTimecardType;
	}

	public void setPreviousTimecardType(String previousTimecardType) {
		this.previousTimecardType = previousTimecardType;
	}

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public Integer getClientEmployeeId() {
		return clientEmployeeId;
	}

	public void setClientEmployeeId(Integer clientEmployeeId) {
		this.clientEmployeeId = clientEmployeeId;
	}

	public Integer getOccupationId() {
		return occupationId;
	}

	public void setOccupationId(Integer occupationId) {
		this.occupationId = occupationId;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getIsFlagged() {
		return isFlagged;
	}

	public void setIsFlagged(Integer isFlagged) {
		this.isFlagged = isFlagged;
	}

	public String getCheckMemo() {
		return checkMemo;
	}

	public void setCheckMemo(String checkMemo) {
		this.checkMemo = checkMemo;
	}

	public Long getBatchAdjustedFrom() {
		return batchAdjustedFrom;
	}

	public void setBatchAdjustedFrom(Long batchAdjustedFrom) {
		this.batchAdjustedFrom = batchAdjustedFrom;
	}

	public Long getBatchAdjustedTo() {
		return batchAdjustedTo;
	}

	public void setBatchAdjustedTo(Long batchAdjustedTo) {
		this.batchAdjustedTo = batchAdjustedTo;
	}

	public Integer getNotes() {
		return notes;
	}

	public void setNotes(Integer notes) {
		this.notes = notes;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getPayFrequency() {
		return payFrequency;
	}

	public void setPayFrequency(String payFrequency) {
		this.payFrequency = payFrequency;
	}

	public String getWorkPeriod() {
		return workPeriod;
	}

	public void setWorkPeriod(String workPeriod) {
		this.workPeriod = workPeriod;
	}

	public String getAdjustmentType() {
		return adjustmentType;
	}

	public void setAdjustmentType(String adjustmentType) {
		this.adjustmentType = adjustmentType;
	}

	public String getVoidType() {
		return voidType;
	}

	public void setVoidType(String voidType) {
		this.voidType = voidType;
	}

	public String getUnions() {
		return unions;
	}

	public void setUnions(String unions) {
		this.unions = unions;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getTimecardCount() {
		return timecardCount;
	}

	public void setTimecardCount(Integer timecardCount) {
		this.timecardCount = timecardCount;
	}

	public BigDecimal getBatchTotalGross() {
		return batchTotalGross;
	}

	public void setBatchTotalGross(BigDecimal batchTotalGross) {
		this.batchTotalGross = batchTotalGross;
	}

	public BigDecimal getBatchTotalEstimatedGross() {
		return batchTotalEstimatedGross;
	}

	public void setBatchTotalEstimatedGross(BigDecimal batchTotalEstimatedGross) {
		this.batchTotalEstimatedGross = batchTotalEstimatedGross;
	}

	public Integer getBatchFlaggedCount() {
		return batchFlaggedCount;
	}

	public void setBatchFlaggedCount(Integer batchFlaggedCount) {
		this.batchFlaggedCount = batchFlaggedCount;
	}

	public Integer getBatchErrorCount() {
		return batchErrorCount;
	}

	public void setBatchErrorCount(Integer batchErrorCount) {
		this.batchErrorCount = batchErrorCount;
	}

	public String getBatchStatus() {
		return batchStatus;
	}

	public void setBatchStatus(String batchStatus) {
		this.batchStatus = batchStatus;
	}

	public String getProcessStatus() {
		return processStatus;
	}

	public void setProcessStatus(String processStatus) {
		this.processStatus = processStatus;
	}

	public Date getDueDate() {
		return dueDate;
	}

	public void setDueDate(Date dueDate) {
		this.dueDate = dueDate;
	}

	public Date getCreatedDate() {
		return createdDate;
	}

	public void setCreatedDate(Date createdDate) {
		this.createdDate = createdDate;
	}

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
	}

	public Integer getIsChecksPrinted() {
		return isChecksPrinted;
	}

	public void setIsChecksPrinted(Integer isChecksPrinted) {
		this.isChecksPrinted = isChecksPrinted;
	}

	public Integer getReportAuditId() {
		return reportAuditId;
	}

	public void setReportAuditId(Integer reportAuditId) {
		this.reportAuditId = reportAuditId;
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

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public Integer getIsScaleRateExists() {
		return isScaleRateExists;
	}

	public void setIsScaleRateExists(Integer isScaleRateExists) {
		this.isScaleRateExists = isScaleRateExists;
	}

	public String getEffectiveScaleRateMessage() {
		return effectiveScaleRateMessage;
	}

	public void setEffectiveScaleRateMessage(String effectiveScaleRateMessage) {
		this.effectiveScaleRateMessage = effectiveScaleRateMessage;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}

	public Integer getOffsetRecordCount() {
		return offsetRecordCount;
	}

	public void setOffsetRecordCount(Integer offsetRecordCount) {
		this.offsetRecordCount = offsetRecordCount;
	}

	public Integer getIsAutoTimeCardRefresh() {
		return isAutoTimeCardRefresh;
	}

	public void setIsAutoTimeCardRefresh(Integer isAutoTimeCardRefresh) {
		this.isAutoTimeCardRefresh = isAutoTimeCardRefresh;
	}

	public Integer getIsUnlockCommonOccupationPayRates() {
		return isUnlockCommonOccupationPayRates;
	}

	public void setIsUnlockCommonOccupationPayRates(Integer isUnlockCommonOccupationPayRates) {
		this.isUnlockCommonOccupationPayRates = isUnlockCommonOccupationPayRates;
	}

	public String getWorkLocation() {
		return workLocation;
	}

	public void setWorkLocation(String workLocation) {
		this.workLocation = workLocation;
	}

	public Integer getIsPensionAdjustment() {
		return isPensionAdjustment;
	}

	public void setIsPensionAdjustment(Integer isPensionAdjustment) {
		this.isPensionAdjustment = isPensionAdjustment;
	}

	public Integer getIsDoNotReCalculateEmployerTaxes() {
		return isDoNotReCalculateEmployerTaxes;
	}

	public void setIsDoNotReCalculateEmployerTaxes(Integer isDoNotReCalculateEmployerTaxes) {
		this.isDoNotReCalculateEmployerTaxes = isDoNotReCalculateEmployerTaxes;
	}

	public Integer getIsDoNotReCalculateEmployeeTaxes() {
		return isDoNotReCalculateEmployeeTaxes;
	}

	public void setIsDoNotReCalculateEmployeeTaxes(Integer isDoNotReCalculateEmployeeTaxes) {
		this.isDoNotReCalculateEmployeeTaxes = isDoNotReCalculateEmployeeTaxes;
	}

	public Integer getIsDoNotReCalculateWorkersComp() {
		return isDoNotReCalculateWorkersComp;
	}

	public void setIsDoNotReCalculateWorkersComp(Integer isDoNotReCalculateWorkersComp) {
		this.isDoNotReCalculateWorkersComp = isDoNotReCalculateWorkersComp;
	}

	public Integer getIsDoNotReCalculateHandlingFees() {
		return isDoNotReCalculateHandlingFees;
	}

	public void setIsDoNotReCalculateHandlingFees(Integer isDoNotReCalculateHandlingFees) {
		this.isDoNotReCalculateHandlingFees = isDoNotReCalculateHandlingFees;
	}

	public Integer getIsReduceFWT() {
		return isReduceFWT;
	}

	public void setIsReduceFWT(Integer isReduceFWT) {
		this.isReduceFWT = isReduceFWT;
	}

	public Integer getIsReduceSWT() {
		return isReduceSWT;
	}

	public void setIsReduceSWT(Integer isReduceSWT) {
		this.isReduceSWT = isReduceSWT;
	}

	public Integer getIsResidentAddress() {
		return isResidentAddress;
	}

	public void setIsResidentAddress(Integer isResidentAddress) {
		this.isResidentAddress = isResidentAddress;
	}

	public Integer getIsFederalStateW4s() {
		return isFederalStateW4s;
	}

	public void setIsFederalStateW4s(Integer isFederalStateW4s) {
		this.isFederalStateW4s = isFederalStateW4s;
	}

	public Integer getIsRefundOriginalHF() {
		return isRefundOriginalHF;
	}

	public void setIsRefundOriginalHF(Integer isRefundOriginalHF) {
		this.isRefundOriginalHF = isRefundOriginalHF;
	}

	public Integer getIsForceMTFRefund() {
		return isForceMTFRefund;
	}

	public void setIsForceMTFRefund(Integer isForceMTFRefund) {
		this.isForceMTFRefund = isForceMTFRefund;
	}

	public Integer getIsForceGarnRefund() {
		return isForceGarnRefund;
	}

	public void setIsForceGarnRefund(Integer isForceGarnRefund) {
		this.isForceGarnRefund = isForceGarnRefund;
	}

	public String getAdjustmentReason() {
		return adjustmentReason;
	}

	public void setAdjustmentReason(String adjustmentReason) {
		this.adjustmentReason = adjustmentReason;
	}

	public Integer getIsErrored() {
		return isErrored;
	}

	public void setIsErrored(Integer isErrored) {
		this.isErrored = isErrored;
	}

	public Integer getPayrollSourceId() {
		return payrollSourceId;
	}

	public void setPayrollSourceId(Integer payrollSourceId) {
		this.payrollSourceId = payrollSourceId;
	}
	public BigDecimal getPaidGross() {
		return paidGross;
	}
	public void setPaidGross(BigDecimal paidGross) {
		this.paidGross = paidGross;
	}

	public Integer getIsBatchDefault() {
		return isBatchDefault;
	}

	public void setIsBatchDefault(Integer isBatchDefault) {
		this.isBatchDefault = isBatchDefault;
	}

	public String getTimecardStatus() {
		return timecardStatus;
	}

	public void setTimecardStatus(String timecardStatus) {
		this.timecardStatus = timecardStatus;
	}

	public String getCorpName() {
		return corpName;
	}

	public void setCorpName(String corpName) {
		this.corpName = corpName;
	}

	public String getEorStatus() {
		return eorStatus;
	}

	public void setEorStatus(String eorStatus) {
		this.eorStatus = eorStatus;
	}

	public String getTimecardPayrollSource() {
		return timecardPayrollSource;
	}

	public void setTimecardPayrollSource(String timecardPayrollSource) {
		this.timecardPayrollSource = timecardPayrollSource;
	}
	public Integer getClientEmployeeAlternateID() {
		return clientEmployeeAlternateID;
	}
	public void setClientEmployeeAlternateID(Integer clientEmployeeAlternateID) {
		this.clientEmployeeAlternateID = clientEmployeeAlternateID;
	}

	public String getImportFileReference() {
		return importFileReference;
	}

	public void setImportFileReference(String importFileReference) {
		this.importFileReference = importFileReference;
	}

	public Integer getBatchWarningCount() {
		return batchWarningCount;
	}

	public void setBatchWarningCount(Integer batchWarningCount) {
		this.batchWarningCount = batchWarningCount;
	}

	public Integer getIsTimecardWarnings() {
		return isTimecardWarnings;
	}

	public void setIsTimecardWarnings(Integer isTimecardWarnings) {
		this.isTimecardWarnings = isTimecardWarnings;
	}

    public BigDecimal getExpectedTimecardGross() {
        return expectedTimecardGross;
    }
    public void setExpectedTimecardGross(BigDecimal expectedTimecardGross) {
        this.expectedTimecardGross = expectedTimecardGross;
    }
    public Integer getExpectedTimecardCount() {
        return expectedTimecardCount;
    }
    public void setExpectedTimecardCount(Integer expectedTimecardCount) {
        this.expectedTimecardCount = expectedTimecardCount;
    }
    public Integer getErrorsCount() {
        return errorsCount;
    }
    public void setErrorsCount(Integer errorsCount) {
        this.errorsCount = errorsCount;
    }
    public Integer getWarningsCount() {
        return warningsCount;
    }
    public void setWarningsCount(Integer warningsCount) {
        this.warningsCount = warningsCount;
    }
}
