package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnGrossDataDetails implements Serializable {

	private static final long serialVersionUID = 1L;

	private String country;

	private String locationCode; // workGeoCode

	private String municipalityCode;

	private String schoolDistrictCode;

	private String transitCode;

	private BigDecimal wages;

	private BigDecimal hours;

	private int isSupplementalPay;

	private BigDecimal canadaFedWages;

	private int locationId;

	private String workCountry;

	private String workState;

	private String workCity;

	private int jeddId;

	public String getCountry() {
		return country;
	}

	public void setCountry(String country) {
		this.country = country;
	}

	public String getLocationCode() {
		return locationCode;
	}

	public void setLocationCode(String locationCode) {
		this.locationCode = locationCode;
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

	public String getTransitCode() {
		return transitCode;
	}

	public void setTransitCode(String transitCode) {
		this.transitCode = transitCode;
	}

	public BigDecimal getWages() {
		return wages;
	}

	public void setWages(BigDecimal wages) {
		this.wages = wages;
	}

	public BigDecimal getHours() {
		return hours;
	}

	public void setHours(BigDecimal hours) {
		this.hours = hours;
	}

	public int getIsSupplementalPay() {
		return isSupplementalPay;
	}

	public void setIsSupplementalPay(int isSupplementalPay) {
		this.isSupplementalPay = isSupplementalPay;
	}

	public BigDecimal getCanadaFedWages() {
		return canadaFedWages;
	}

	public void setCanadaFedWages(BigDecimal canadaFedWages) {
		this.canadaFedWages = canadaFedWages;
	}

	public int getLocationId() {
		return locationId;
	}

	public void setLocationId(int locationId) {
		this.locationId = locationId;
	}

	public String getWorkCountry() {
		return workCountry;
	}

	public void setWorkCountry(String workCountry) {
		this.workCountry = workCountry;
	}

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

	public String getWorkCity() {
		return workCity;
	}

	public void setWorkCity(String workCity) {
		this.workCity = workCity;
	}

	public int getJeddId() {
		return jeddId;
	}

	public void setJeddId(int jeddId) {
		this.jeddId = jeddId;
	}

}
