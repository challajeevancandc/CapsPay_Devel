package com.capspay.dto.system;

import java.io.Serializable;

public class LocationDto implements Serializable {

	private static final long serialVersionUID = 4498128237127791498L;

	private Long id;
	private String locCode;
	private String locName;
	private String locState;
	private String locLocalTaxCode;
	private String address1;
	private String city;
	private String state;
	private String zip;
	private String country;
	private String geocode;
	private String municipalityCode;
	private String schoolDistrictCode;
	private String transitDistrictCode;
	private Integer isHideOnExternal;
	private Integer deleted;
	private Integer updateCount;
	private String updateDatetime;
	private Long updateUser;
	private Boolean success = false;

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getLocCode() {
		return locCode;
	}

	public void setLocCode(String locCode) {
		this.locCode = locCode;
	}

	public String getLocName() {
		return locName;
	}

	public void setLocName(String locName) {
		this.locName = locName;
	}

	public String getLocState() {
		return locState;
	}

	public void setLocState(String locState) {
		this.locState = locState;
	}

	public String getLocLocalTaxCode() {
		return locLocalTaxCode;
	}

	public void setLocLocalTaxCode(String locLocalTaxCode) {
		this.locLocalTaxCode = locLocalTaxCode;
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

	public Integer getIsHideOnExternal() {
		return isHideOnExternal;
	}

	public void setIsHideOnExternal(Integer isHideOnExternal) {
		this.isHideOnExternal = isHideOnExternal;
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

	public String getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(String updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
