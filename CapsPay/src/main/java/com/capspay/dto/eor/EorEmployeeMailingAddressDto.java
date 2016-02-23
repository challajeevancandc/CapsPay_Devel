package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class EorEmployeeMailingAddressDto implements Serializable {

	private static final long serialVersionUID = 4772859846252416755L;

	private Integer mailingEorEmployeeAddressId;
	private Integer mailingEorEmployeeId;
	private String mailingAddressType;
	private String mailingEffectiveDate;
	private String mailingAddressLine1;
	private String mailingAddressLine2;
	private String mailingCity;
	private String mailingState;
	private String mailingCountry;
	private String mailingZip;
	private String mailingAddressGeocode;
	private String mailingMunicipalityCode;
	private String mailingSchoolDistrictCode;
	private String mailingTransitDistrictCode;
	private Integer mailingIsMailingActive;
	private Integer mailingDeleted;
	private Integer mailingUpdateCount;
	private Date mailingUpdateDatetime;
	private Date mailingCreateDatetime;
	private Integer mailingUpdateUser;
	private Integer mailingIsLatest;

	public Integer getMailingEorEmployeeAddressId() {
		return mailingEorEmployeeAddressId;
	}

	public void setMailingEorEmployeeAddressId(
			Integer mailingEorEmployeeAddressId) {
		this.mailingEorEmployeeAddressId = mailingEorEmployeeAddressId;
	}

	public Integer getMailingEorEmployeeId() {
		return mailingEorEmployeeId;
	}

	public void setMailingEorEmployeeId(Integer mailingEorEmployeeId) {
		this.mailingEorEmployeeId = mailingEorEmployeeId;
	}

	public String getMailingAddressType() {
		return mailingAddressType;
	}

	public void setMailingAddressType(String mailingAddressType) {
		this.mailingAddressType = mailingAddressType;
	}

	public String getMailingEffectiveDate() {
		return mailingEffectiveDate;
	}

	public void setMailingEffectiveDate(String mailingEffectiveDate) {
		this.mailingEffectiveDate = mailingEffectiveDate;
	}

	public String getMailingAddressLine1() {
		return mailingAddressLine1;
	}

	public void setMailingAddressLine1(String mailingAddressLine1) {
		this.mailingAddressLine1 = mailingAddressLine1;
	}

	public String getMailingAddressLine2() {
		return mailingAddressLine2;
	}

	public void setMailingAddressLine2(String mailingAddressLine2) {
		this.mailingAddressLine2 = mailingAddressLine2;
	}

	public String getMailingCity() {
		return mailingCity;
	}

	public void setMailingCity(String mailingCity) {
		this.mailingCity = mailingCity;
	}

	public String getMailingState() {
		return mailingState;
	}

	public void setMailingState(String mailingState) {
		this.mailingState = mailingState;
	}

	public String getMailingCountry() {
		return mailingCountry;
	}

	public void setMailingCountry(String mailingCountry) {
		this.mailingCountry = mailingCountry;
	}

	public String getMailingZip() {
		return mailingZip;
	}

	public void setMailingZip(String mailingZip) {
		this.mailingZip = mailingZip;
	}

	public String getMailingAddressGeocode() {
		return mailingAddressGeocode;
	}

	public void setMailingAddressGeocode(String mailingAddressGeocode) {
		this.mailingAddressGeocode = mailingAddressGeocode;
	}

	public String getMailingMunicipalityCode() {
		return mailingMunicipalityCode;
	}

	public void setMailingMunicipalityCode(String mailingMunicipalityCode) {
		this.mailingMunicipalityCode = mailingMunicipalityCode;
	}

	public String getMailingSchoolDistrictCode() {
		return mailingSchoolDistrictCode;
	}

	public void setMailingSchoolDistrictCode(String mailingSchoolDistrictCode) {
		this.mailingSchoolDistrictCode = mailingSchoolDistrictCode;
	}

	public String getMailingTransitDistrictCode() {
		return mailingTransitDistrictCode;
	}

	public void setMailingTransitDistrictCode(String mailingTransitDistrictCode) {
		this.mailingTransitDistrictCode = mailingTransitDistrictCode;
	}

	public Integer getMailingIsMailingActive() {
		return mailingIsMailingActive;
	}

	public void setMailingIsMailingActive(Integer mailingIsMailingActive) {
		this.mailingIsMailingActive = mailingIsMailingActive;
	}

	public Integer getMailingDeleted() {
		return mailingDeleted;
	}

	public void setMailingDeleted(Integer mailingDeleted) {
		this.mailingDeleted = mailingDeleted;
	}

	public Integer getMailingUpdateCount() {
		return mailingUpdateCount;
	}

	public void setMailingUpdateCount(Integer mailingUpdateCount) {
		this.mailingUpdateCount = mailingUpdateCount;
	}

	public Date getMailingUpdateDatetime() {
		return mailingUpdateDatetime;
	}

	public void setMailingUpdateDatetime(Date mailingUpdateDatetime) {
		this.mailingUpdateDatetime = mailingUpdateDatetime;
	}

	public Date getMailingCreateDatetime() {
		return mailingCreateDatetime;
	}

	public void setMailingCreateDatetime(Date mailingCreateDatetime) {
		this.mailingCreateDatetime = mailingCreateDatetime;
	}

	public Integer getMailingUpdateUser() {
		return mailingUpdateUser;
	}

	public void setMailingUpdateUser(Integer mailingUpdateUser) {
		this.mailingUpdateUser = mailingUpdateUser;
	}

	public Integer getMailingIsLatest() {
		return mailingIsLatest;
	}

	public void setMailingIsLatest(Integer mailingIsLatest) {
		this.mailingIsLatest = mailingIsLatest;
	}

}