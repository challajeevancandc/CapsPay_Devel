package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class EorEmployeePermanentAddressDto implements Serializable {

	private static final long serialVersionUID = -7532885203120824503L;

	private Integer pEorEmployeeAddressId;
	private Integer pEorEmployeeId;
	private String pAddressType;
	private String pEffectiveDate;
	private String pAddressLine1;
	private String pAddressLine2;
	private String pCity;
	private String pState;
	private String pCountry;
	private String pZip;
	private String pAddressGeocode;
	private String pMunicipalityCode;
	private String pSchoolDistrictCode;
	private String pTransitDistrictCode;
	private Integer pIsMailingActive;
	private Integer pDeleted;
	private Integer pUpdateCount;
	private Date pUpdateDatetime;
	private Date pCreateDatetime;
	private Integer pUpdateUser;
	private Integer pIsLatest;

	public Integer getpEorEmployeeAddressId() {
		return pEorEmployeeAddressId;
	}

	public void setpEorEmployeeAddressId(Integer pEorEmployeeAddressId) {
		this.pEorEmployeeAddressId = pEorEmployeeAddressId;
	}

	public Integer getpEorEmployeeId() {
		return pEorEmployeeId;
	}

	public void setpEorEmployeeId(Integer pEorEmployeeId) {
		this.pEorEmployeeId = pEorEmployeeId;
	}

	public String getpAddressType() {
		return pAddressType;
	}

	public void setpAddressType(String pAddressType) {
		this.pAddressType = pAddressType;
	}

	public String getpEffectiveDate() {
		return pEffectiveDate;
	}

	public void setpEffectiveDate(String pEffectiveDate) {
		this.pEffectiveDate = pEffectiveDate;
	}

	public String getpAddressLine1() {
		return pAddressLine1;
	}

	public void setpAddressLine1(String pAddressLine1) {
		this.pAddressLine1 = pAddressLine1;
	}

	public String getpAddressLine2() {
		return pAddressLine2;
	}

	public void setpAddressLine2(String pAddressLine2) {
		this.pAddressLine2 = pAddressLine2;
	}

	public String getpCity() {
		return pCity;
	}

	public void setpCity(String pCity) {
		this.pCity = pCity;
	}

	public String getpState() {
		return pState;
	}

	public void setpState(String pState) {
		this.pState = pState;
	}

	public String getpCountry() {
		return pCountry;
	}

	public void setpCountry(String pCountry) {
		this.pCountry = pCountry;
	}

	public String getpZip() {
		return pZip;
	}

	public void setpZip(String pZip) {
		this.pZip = pZip;
	}

	public String getpAddressGeocode() {
		return pAddressGeocode;
	}

	public void setpAddressGeocode(String pAddressGeocode) {
		this.pAddressGeocode = pAddressGeocode;
	}

	public String getpMunicipalityCode() {
		return pMunicipalityCode;
	}

	public void setpMunicipalityCode(String pMunicipalityCode) {
		this.pMunicipalityCode = pMunicipalityCode;
	}

	public String getpSchoolDistrictCode() {
		return pSchoolDistrictCode;
	}

	public void setpSchoolDistrictCode(String pSchoolDistrictCode) {
		this.pSchoolDistrictCode = pSchoolDistrictCode;
	}

	public String getpTransitDistrictCode() {
		return pTransitDistrictCode;
	}

	public void setpTransitDistrictCode(String pTransitDistrictCode) {
		this.pTransitDistrictCode = pTransitDistrictCode;
	}

	public Integer getpIsMailingActive() {
		return pIsMailingActive;
	}

	public void setpIsMailingActive(Integer pIsMailingActive) {
		this.pIsMailingActive = pIsMailingActive;
	}

	public Integer getpDeleted() {
		return pDeleted;
	}

	public void setpDeleted(Integer pDeleted) {
		this.pDeleted = pDeleted;
	}

	public Integer getpUpdateCount() {
		return pUpdateCount;
	}

	public void setpUpdateCount(Integer pUpdateCount) {
		this.pUpdateCount = pUpdateCount;
	}

	public Date getpUpdateDatetime() {
		return pUpdateDatetime;
	}

	public void setpUpdateDatetime(Date pUpdateDatetime) {
		this.pUpdateDatetime = pUpdateDatetime;
	}

	public Date getpCreateDatetime() {
		return pCreateDatetime;
	}

	public void setpCreateDatetime(Date pCreateDatetime) {
		this.pCreateDatetime = pCreateDatetime;
	}

	public Integer getpUpdateUser() {
		return pUpdateUser;
	}

	public void setpUpdateUser(Integer pUpdateUser) {
		this.pUpdateUser = pUpdateUser;
	}

	public Integer getpIsLatest() {
		return pIsLatest;
	}

	public void setpIsLatest(Integer pIsLatest) {
		this.pIsLatest = pIsLatest;
	}


}