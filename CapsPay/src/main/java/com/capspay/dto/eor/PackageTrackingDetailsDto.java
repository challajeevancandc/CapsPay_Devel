package com.capspay.dto.eor;

import java.io.Serializable;

public class PackageTrackingDetailsDto implements Serializable {
	
	private static final long serialVersionUID = 1L;
	private String packageTrackingId;	
	private String capspayTrackingId;
	private String fileKeys;
	private String tcDocumentPageNumbers;
	private Integer clientId; 
	private Integer projectId;
	
	public String getPackageTrackingId() {
		return packageTrackingId;
	}
	public void setPackageTrackingId(String packageTrackingId) {
		this.packageTrackingId = packageTrackingId;
	}
	public String getCapspayTrackingId() {
		return capspayTrackingId;
	}
	public void setCapspayTrackingId(String capspayTrackingId) {
		this.capspayTrackingId = capspayTrackingId;
	}
	public String getFileKeys() {
		return fileKeys;
	}
	public void setFileKeys(String fileKeys) {
		this.fileKeys = fileKeys;
	}
	public String getTcDocumentPageNumbers() {
		return tcDocumentPageNumbers;
	}
	public void setTcDocumentPageNumbers(String tcDocumentPageNumbers) {
		this.tcDocumentPageNumbers = tcDocumentPageNumbers;
	}
	public Integer getClientId() {
		return clientId;
	}
	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}
	public Integer getProjectId() {
		return projectId;
	}
	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}
}
