package com.capspay.dto.inquiry;

import java.io.Serializable;

public class EmployeeBatchInquiryDto implements Serializable {

	private static final long serialVersionUID = 7446295383626927418L;

	private Long batchId;
	private String batchType;
	private String batchDescription;
	private String batchStatus;

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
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

}
