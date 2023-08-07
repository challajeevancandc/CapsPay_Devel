package com.capspay.upload.studioplus.vo;

import com.fasterxml.jackson.annotation.JsonProperty;

public class FileUploadInput {
	
	@JsonProperty("APICode")
	private String APICode;
	private String projectMlId;
	private String fileName;
	private String categoryName;
	private String weekEnding;
	private String invoiceType;
	private String metaAttributes;
	
	
	@JsonProperty("APICode")
	public String getAPICode() {
		return APICode;
	}
	public void setAPICode(String APICode) {
		this.APICode = APICode;
	}
	public String getProjectMlId() {
		return projectMlId;
	}
	public void setProjectMlId(String projectMlId) {
		this.projectMlId = projectMlId;
	}
	public String getFileName() {
		return fileName;
	}
	public void setFileName(String fileName) {
		this.fileName = fileName;
	}
	public String getCategoryName() {
		return categoryName;
	}
	public void setCategoryName(String categoryName) {
		this.categoryName = categoryName;
	}
	public String getWeekEnding() {
		return weekEnding;
	}
	public void setWeekEnding(String weekEnding) {
		this.weekEnding = weekEnding;
	}
	public String getInvoiceType() {
		return invoiceType;
	}
	public void setInvoiceType(String invoiceType) {
		this.invoiceType = invoiceType;
	}
	public String getMetaAttributes() {
		return metaAttributes;
	}
	public void setMetaAttributes(String metaAttributes) {
		this.metaAttributes = metaAttributes;
	}	
}
