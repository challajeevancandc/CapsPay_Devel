package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnGarnishmentRecoupDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long paySheetId;

	private Integer workPeriod;

	private Integer timecardDeductionId;

	private BigDecimal recoupAmount = BigDecimal.ZERO;

	private BigDecimal netAmount = BigDecimal.ZERO;

	public Long getPaySheetId() {
		return paySheetId;
	}

	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}

	public Integer getWorkPeriod() {
		return workPeriod;
	}

	public void setWorkPeriod(Integer workPeriod) {
		this.workPeriod = workPeriod;
	}

	public Integer getTimecardDeductionId() {
		return timecardDeductionId;
	}

	public void setTimecardDeductionId(Integer timecardDeductionId) {
		this.timecardDeductionId = timecardDeductionId;
	}

	public BigDecimal getRecoupAmount() {
		return recoupAmount;
	}

	public void setRecoupAmount(BigDecimal recoupAmount) {
		this.recoupAmount = recoupAmount;
	}

	public BigDecimal getNetAmount() {
		return netAmount;
	}

	public void setNetAmount(BigDecimal netAmount) {
		this.netAmount = netAmount;
	}

}
