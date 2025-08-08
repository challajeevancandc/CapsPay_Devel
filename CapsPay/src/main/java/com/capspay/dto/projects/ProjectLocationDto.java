package com.capspay.dto.projects;

import java.io.Serializable;
import java.util.Date;

import com.capspay.utils.CommonUtil;
import com.fasterxml.jackson.annotation.JsonFormat;

public class ProjectLocationDto implements Serializable {

	private static final long serialVersionUID = 8444814685514730852L;

	private Integer projectLocationId;
	private Integer locationId;
	private Integer projectId;
	private String address1;
	private String city;
	private String state;
	private String zip;
	private String country;
	private String geocode;
	private String municipalityCode;
	private String schoolDistrictCode;
	private String transitDistrictCode;
	private Integer deleted;
	private Integer updateCount;	
	@JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss")
	private Date updateDatetime;
	private Integer updateUser;

	private String locationCode;
	private String locationState;
	private String locationLocalTaxCode;
	private String locationName;
	private String userId;
	private String message;
	private String batchUse;
	private int isProjectForm = 0;
	Integer isInUse;
	private Integer isFMSRequest=0;
	
	private String source;

	public String getLocationState() {
		return locationState;
	}

	public void setLocationState(String locationState) {
		this.locationState = locationState;
	}

	public String getLocationLocalTaxCode() {
		return locationLocalTaxCode;
	}

	public void setLocationLocalTaxCode(String locationLocalTaxCode) {
		this.locationLocalTaxCode = locationLocalTaxCode;
	}

	public Integer getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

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

	public String getZip() {
		return zip;
	}

	public void setZip(String zip) {
		this.zip = zip;
	}

	public String getCountry() {
		return country;
	}

	public void setCountry(String country) {
		this.country = country;
	}

	public String getGeocode() {
		return geocode;
	}

	public void setGeocode(String geocode) {
		this.geocode = geocode;
	}

	public String getMunicipalityCode() {
		return municipalityCode;
	}

	public void setMunicipalityCode(String municipalityCode) {
		this.municipalityCode = municipalityCode;
	}

	public String getSchoolDistrictCode() {
		return schoolDistrictCode;
	}

	public void setSchoolDistrictCode(String schoolDistrictCode) {
		this.schoolDistrictCode = schoolDistrictCode;
	}

	public String getTransitDistrictCode() {
		return transitDistrictCode;
	}

	public void setTransitDistrictCode(String transitDistrictCode) {
		this.transitDistrictCode = transitDistrictCode;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getLocationCode() {
		return locationCode;
	}

	public void setLocationCode(String locationCode) {
		this.locationCode = locationCode;
	}

	public String getLocationName() {
		return locationName;
	}

	public void setLocationName(String locationName) {
		this.locationName = locationName;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public String getBatchUse() {
		return batchUse;
	}

	public void setBatchUse(String batchUse) {
		this.batchUse = batchUse;
	}

	public int getIsProjectForm() {
		return isProjectForm;
	}

	public void setIsProjectForm(int isProjectForm) {
		this.isProjectForm = isProjectForm;
	}
	
		public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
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

	public Integer getIsFMSRequest() {
		return isFMSRequest;
	}

	public void setIsFMSRequest(Integer isFMSRequest) {
		this.isFMSRequest = isFMSRequest;
	}
}
