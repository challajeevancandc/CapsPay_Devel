package com.capspay.dto.batch;

import java.io.Serializable;
import java.math.BigDecimal;

public class TimecardHeaderDetailsDto implements Serializable {

	private static final long serialVersionUID = 4446173738910260677L;

	private Integer timecardCount;
	private BigDecimal batchTotalGross;
	private BigDecimal batchTotalEstimatedGross;
	private Integer batchFlaggedCount;
	private Integer batchErrorCount;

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

}
