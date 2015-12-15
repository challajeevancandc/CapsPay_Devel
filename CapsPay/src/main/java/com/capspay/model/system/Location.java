package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

/**
 * 
 * @author svangara
 * 
 */
@NamedQueries({
		@NamedQuery(name = "Location.getLocationComboList", 
							query = "SELECT l FROM Location l WHERE l.deleted = 0 ORDER BY l.locationCode, l.locationName") 
		})

@Entity
@Table(name = "Su_Location")
public class Location implements Serializable {
	private static final long serialVersionUID = 2055626922012384863L;

	public static final String GET_LOCATION_COMBO_LIST = "Location.getLocationComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Location_Id")
	private Integer locationId;

	@Column(name = "Loc_Code")
	private String locationCode;

	@Column(name = "Loc_Name")
	private String locationName;

	@Column(name = "Loc_State")
	private String locationState;

	@Column(name = "Loc_Local_Tax_Code")
	private String locationLocalTaxCode;

	@Column(name = "Addr_Line_1")
	private String address1;

	@Column(name = "City")
	private String city;

	@Column(name = "State")
	private String state;

	@Column(name = "Zip")
	private String zip;

	@Column(name = "Country")
	private String country;

	@Column(name = "Geocode")
	private String geocode;

	@Column(name = "Municipality_Code")
	private String municipalityCode;

	@Column(name = "School_District_Code")
	private String schoolDistrictCode;

	@Column(name = "Transit_District_Code")
	private String transitDistrictCode;

	@Column(name = "Is_Hide_On_External")
	private Integer isHideOnExternal;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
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

}
