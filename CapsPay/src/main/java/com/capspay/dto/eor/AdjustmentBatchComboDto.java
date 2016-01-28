package com.capspay.dto.eor;

import java.io.Serializable;

public class AdjustmentBatchComboDto implements Serializable {

	private static final long serialVersionUID = 6010369675078751621L;

	private Long batchId;
	private Integer projectId;
	private Integer officeId;
	private Integer invoiceOfficeId;
	private String batchType;
	private String batchDescription;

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

	public Integer getInvoiceOfficeId() {
		return invoiceOfficeId;
	}

	public void setInvoiceOfficeId(Integer invoiceOfficeId) {
		this.invoiceOfficeId = invoiceOfficeId;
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

}
