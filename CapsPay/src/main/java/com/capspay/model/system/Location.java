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
 * model for System Location
 * 
 * @author svangara
 * 
 */
@NamedQueries({
		@NamedQuery(name = "Location.getAllLocationDetails", 
							 	query = "SELECT l FROM Location l WHERE l.deleted = 0 ORDER BY l.locCode,l.locName,l.locState,l.locLocalTaxCode"),
		@NamedQuery(name = "Location.getLocationComboList", 
								query = "SELECT l.locationId,l.locCode,l.locName FROM Location l WHERE l.deleted = 0 ORDER BY l.locCode, l.locName") 
		})

@Entity
@Table(name = "su_location")
public class Location implements Serializable {
	private static final long serialVersionUID = 2055626922012384863L;
	
	public static final String GET_LOCATION_LIST_BY_EOR = "Location.getAllLocationDetails";
	public static final String GET_LOCATION_COMBO_LIST_BY_EOR = "Location.getLocationComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idLocation")
	private Long locationId;

	@Column(name = "loc_code")
	private String locCode;

	@Column(name = "loc_name")
	private String locName;

	@Column(name = "loc_state")
	private String locState;

	@Column(name = "loc_local_tax_code")
	private String locLocalTaxCode;

	@Column(name = "address_1")
	private String address1;

	@Column(name = "city")
	private String city;

	@Column(name = "state")
	private String state;

	@Column(name = "zip")
	private String zip;

	@Column(name = "country")
	private String country;

	@Column(name = "geocode")
	private String geocode;

	@Column(name = "municipality_code")
	private String municipalityCode;

	@Column(name = "school_district_code")
	private String schoolDistrictCode;

	@Column(name = "transit_district_code")
	private String transitDistrictCode;

	@Column(name = "is_hide_on_external")
	private Integer isHideOnExternal;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getLocationId() {
		return locationId;
	}

	public void setLocationId(Long locationId) {
		this.locationId = locationId;
	}

	public void setLocCode(String locCode) {
		this.locCode = locCode;
	}

	public String getLocCode() {
		return locCode;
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
		if (deleted == null) {
			this.deleted = 0;
		} else {
			this.deleted = deleted;
		}
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		if (updateCount == null) {
			this.updateCount = 0;
		} else {
			this.updateCount = updateCount + 1;
		}
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		Date today = new Date();
		if (updateDatetime == null) {
			this.updateDatetime = today;
		} else {
			this.updateDatetime = updateDatetime;
		}
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
