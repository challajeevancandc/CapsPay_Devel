package com.capspay.dto.common;

import com.capspay.utils.CommonUtil;
import com.fasterxml.jackson.annotation.JsonIgnore;


public class ProjectLocationResponse {
	
	private Integer isSuccess;
	private String message;
	private Integer projectLocationId;
	private Integer locationId;
	private String address1;
	private String locationName;
	private String locationCode;
	private String city;
	private String state;
	private String country;
	private String zip;
	private Integer isInUse;
	@JsonIgnore
	private String batchUse;
	
	
	public String getAddress1() {
		return address1;
	}
	public void setAddress1(String address1) {
		this.address1 = address1;
	}
	public String getCity() {
		return city;
	}
	public void setCity(String city) {
		this.city = city;
	}
	public String getState() {
		return state;
	}
	public void setState(String state) {
		this.state = state;
	}
	public String getCountry() {
		return country;
	}
	public void setCountry(String country) {
		this.country = country;
	}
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
	public Integer getIsInUse() 
    {
        if((!"".equals(CommonUtil.emptyIfNullOrLiteralNull(this.batchUse)))|| CommonUtil.nullCheck(this.isInUse)==1)
            return 1;
        else
            return 0;
    }
    public void setIsInUse(Integer isInUse) {
        this.isInUse = isInUse;
    }
	public String getLocationName() {
		return locationName;
	}
	public void setLocationName(String locationName) {
		this.locationName = locationName;
	}
	public String getLocationCode() {
		return locationCode;
	}
	public void setLocationCode(String locationCode) {
		this.locationCode = locationCode;
	}

}
