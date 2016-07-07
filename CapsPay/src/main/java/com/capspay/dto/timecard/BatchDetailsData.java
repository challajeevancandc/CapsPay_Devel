package com.capspay.dto.timecard;

import java.io.Serializable;
import java.util.Date;

public class BatchDetailsData implements Serializable {

	private static final long serialVersionUID = -7421563258215955213L;

	private String batchStatus;
	private String batchType;
	private int isAutoTimecardRefresh;
	private int isUnlockCommOccPayRates;
	private Date dueDate;
	private int isEtcBatch;

	public String getBatchStatus() {
		return batchStatus;
	}

	public void setBatchStatus(String batchStatus) {
		this.batchStatus = batchStatus;
	}

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
	}

	public int getIsAutoTimecardRefresh() {
		return isAutoTimecardRefresh;
	}

	public void setIsAutoTimecardRefresh(int isAutoTimecardRefresh) {
		this.isAutoTimecardRefresh = isAutoTimecardRefresh;
	}

	public int getIsUnlockCommOccPayRates() {
		return isUnlockCommOccPayRates;
	}

	public void setIsUnlockCommOccPayRates(int isUnlockCommOccPayRates) {
		this.isUnlockCommOccPayRates = isUnlockCommOccPayRates;
	}

	public Date getDueDate() {
		return dueDate;
	}

	public void setDueDate(Date dueDate) {
		this.dueDate = dueDate;
	}

	public int getIsEtcBatch() {
		return isEtcBatch;
	}

	public void setIsEtcBatch(int isEtcBatch) {
		this.isEtcBatch = isEtcBatch;
	}

}
