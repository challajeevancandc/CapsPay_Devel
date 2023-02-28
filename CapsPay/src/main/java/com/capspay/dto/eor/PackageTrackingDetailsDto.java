package com.capspay.dto.eor;

import java.io.Serializable;

public class PackageTrackingDetailsDto implements Serializable {
	
	private static final long serialVersionUID = 1L;
	private String packageTrackingId;	
	private String capspayTrackingId;
	private String childPackageTrackingId;
	private String fileKeys;
	private String documentPageNumbers;
	private Integer clientId; 
	private Integer projectId;
	private String fileName;
	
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
	public String getChildPackageTrackingId() {
		return childPackageTrackingId;
	}
	public void setChildPackageTrackingId(String childPackageTrackingId) {
		this.childPackageTrackingId = childPackageTrackingId;
	}
	public String getFileKeys() {
		return fileKeys;
	}
	public void setFileKeys(String fileKeys) {
		this.fileKeys = fileKeys;
	}
	public String getDocumentPageNumbers() {
		return documentPageNumbers;
	}
	public void setDocumentPageNumbers(String documentPageNumbers) {
		this.documentPageNumbers = documentPageNumbers;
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
	public String getFileName() {
		return fileName;
	}
	public void setFileName(String fileName) {
		this.fileName = fileName;
	}
}
