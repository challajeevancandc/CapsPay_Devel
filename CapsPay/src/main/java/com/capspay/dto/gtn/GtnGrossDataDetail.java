package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnGrossDataDetail implements Serializable {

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
	private Integer locationId;
	private String workCountry;
	private String workState;
	private String workCity;
	private int jeddId;
	private Integer isWorkedHours;
	private BigDecimal nonWorkedHours = BigDecimal.ZERO;
	private BigDecimal nonWorkedWages = BigDecimal.ZERO;
	private BigDecimal nonTaxableSDIValue = BigDecimal.ZERO;
	private BigDecimal nonTaxableSDISuppValue = BigDecimal.ZERO;
	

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

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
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

	public Integer getIsWorkedHours() {
		return isWorkedHours;
	}

	public void setIsWorkedHours(Integer isWorkedHours) {
		this.isWorkedHours = isWorkedHours;
	}

	public BigDecimal getNonWorkedHours() {
		return nonWorkedHours;
	}

	public void setNonWorkedHours(BigDecimal nonWorkedHours) {
		this.nonWorkedHours = nonWorkedHours;
	}

	public BigDecimal getNonWorkedWages() {
		return nonWorkedWages;
	}

	public void setNonWorkedWages(BigDecimal nonWorkedWages) {
		this.nonWorkedWages = nonWorkedWages;
	}

	public BigDecimal getNonTaxableSDIValue() {
		return nonTaxableSDIValue;
	}

	public void setNonTaxableSDIValue(BigDecimal nonTaxableSDIValue) {
		this.nonTaxableSDIValue = nonTaxableSDIValue;
	}

	public BigDecimal getNonTaxableSDISuppValue() {
		return nonTaxableSDISuppValue;
	}

	public void setNonTaxableSDISuppValue(BigDecimal nonTaxableSDISuppValue) {
		this.nonTaxableSDISuppValue = nonTaxableSDISuppValue;
	}

}
