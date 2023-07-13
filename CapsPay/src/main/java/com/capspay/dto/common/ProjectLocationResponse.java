package com.capspay.dto.common;

public class ProjectLocationResponse {
	
	private Integer isSuccess;
	private String message;
	private Integer locationId;
	private Integer projectLocationId;
	private String batchUse;
	private String zip;
	public Integer getIsSuccess() {
		return isSuccess;
	}
	public void setIsSuccess(Integer isSuccess) {
		this.isSuccess = isSuccess;
	}
	public String getMessage() {
		return message;
	}
	public void setMessage(String message) {
		this.message = message;
	}
	public Integer getLocationId() {
		return locationId;
	}
	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}
	public String getZip() {
		return zip;
	}
	public void setZip(String zip) {
		this.zip = zip;
	}
	public Integer getProjectLocationId() {
		return projectLocationId;
	}
	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}
	public String getBatchUse() {
		return batchUse;
	}
	public void setBatchUse(String batchUse) {
		this.batchUse = batchUse;
	}

}
