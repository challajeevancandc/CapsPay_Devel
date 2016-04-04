package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;

public class EorNetRecoupDto implements Serializable {

	private static final long serialVersionUID = -785654929491434708L;

	private Long paySheetId;
	private Long invoiceGroupId;
	private BigDecimal netAmount;
	private BigDecimal amount;
	private BigDecimal recoupAmount;
	private Integer eorEmployeeDeductionId;
	private Long timecardDeductionId;
	private Long timecardHeaderId;
	private Integer isAdjustmentBatch;

	public Long getPaySheetId() {
		return paySheetId;
	}

	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public BigDecimal getNetAmount() {
		return netAmount;
	}

	public void setNetAmount(BigDecimal netAmount) {
		this.netAmount = netAmount;
	}

	public BigDecimal getRecoupAmount() {
		return recoupAmount;
	}

	public void setRecoupAmount(BigDecimal recoupAmount) {
		this.recoupAmount = recoupAmount;
	}

	public Integer getEorEmployeeDeductionId() {
		return eorEmployeeDeductionId;
	}

	public void setEorEmployeeDeductionId(Integer eorEmployeeDeductionId) {
		this.eorEmployeeDeductionId = eorEmployeeDeductionId;
	}

	public Long getTimecardDeductionId() {
		return timecardDeductionId;
	}

	public void setTimecardDeductionId(Long timecardDeductionId) {
		this.timecardDeductionId = timecardDeductionId;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getIsAdjustmentBatch() {
		return isAdjustmentBatch;
	}

	public void setIsAdjustmentBatch(Integer isAdjustmentBatch) {
		this.isAdjustmentBatch = isAdjustmentBatch;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

}
