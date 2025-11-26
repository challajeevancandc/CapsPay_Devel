package com.capspay.dto.batch;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class TimecardHeaderDetailsDto implements Serializable {

	private static final long serialVersionUID = 4446173738910260677L;

	private Integer timecardCount;
	private BigDecimal batchTotalGross;
	private BigDecimal batchTotalEstimatedGross;
	private Integer batchFlaggedCount;
	private Integer batchErrorCount;
	private Long batchId;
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
	private Long batchAdjustedFrom;
	private Long batchAdjustedTo;
	private Integer isPensionAdjustment;
	private Integer payrollSourceId;
	private String payrollSource;
	private String  importFileReference;
    private BigDecimal expectedTimecardGross = BigDecimal.ZERO;
    private Integer expectedTimecardCount = 0;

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

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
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

	public Integer getIsPensionAdjustment() {
		return isPensionAdjustment;
	}

	public void setIsPensionAdjustment(Integer isPensionAdjustment) {
		this.isPensionAdjustment = isPensionAdjustment;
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

	public String getImportFileReference() {
		return importFileReference;
	}

	public void setImportFileReference(String importFileReference) {
		this.importFileReference = importFileReference;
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
}
