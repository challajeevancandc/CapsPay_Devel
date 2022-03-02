package com.capspay.quartz.schedule.vo;

import java.io.Serializable;
import java.util.List;

public class StudioPlusFileUploadVO implements Serializable{
	
	private Integer invoiceGroupId;
	private String reportName;
	private String batches;
	
	
	public Integer getInvoiceGroupId() {
		return invoiceGroupId;
	}
	public void setInvoiceGroupId(Integer invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}
	public String getReportName() {
		return reportName;
	}
	public void setReportName(String reportName) {
		this.reportName = reportName;
	}
	public String getBatches() {
		return batches;
	}
	public void setBatches(String batches) {
		this.batches = batches;
	}
	
}
