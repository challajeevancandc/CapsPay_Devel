package com.capspay.service.symmetry.impl;

import java.io.Serializable;

public class AddressVerificationData implements Serializable {
	
	private static final long serialVersionUID = 5503990698793882675L;

	String originalAddress;
	String originalAddress1;
	String originalAddress2;
	String originalCity;
	String originalState;
	String originalZip;
	String originalLatitude;
	String originalLongitude;

	String locationCode;
	String municipalityCode;
	String schoolDistrictCode;
	String transitDistrictCode;

	String normalizedAddress;
	String normalizedAddress1;
	String normalizedAddress2;
	String normalizedCity;
	String normalizedState;
	String normalizedZip;
	String normalizedCountryCode;
	String normalizedLatitude;
	String normalizedLongitude;

	int addressPrecision;
	String addressPrecisionMessage;

	String faultcode;
	String faultstring;
	String geocodeStatusCode;
	String geocodeStatusCodeMessage;
	String httpStatus;
	boolean isGeoCoded;
	String errorMessage;
	
	String addressGeocode;
	String country;
	
	String pSDCode;	
	String pSDRate;

	String locationCodeFull;
	
	public String getOriginalAddress() {
		return originalAddress;
	}

	public void setOriginalAddress(String originalAddress) {
		this.originalAddress = originalAddress;
	}

	public String getOriginalAddress1() {
		return originalAddress1;
	}

	public void setOriginalAddress1(String originalAddress1) {
		this.originalAddress1 = originalAddress1;
	}

	public String getOriginalAddress2() {
		return originalAddress2;
	}

	public void setOriginalAddress2(String originalAddress2) {
		this.originalAddress2 = originalAddress2;
	}

	public String getOriginalCity() {
		return originalCity;
	}

	public void setOriginalCity(String originalCity) {
		this.originalCity = originalCity;
	}

	public String getOriginalState() {
		return originalState;
	}

	public void setOriginalState(String originalState) {
		this.originalState = originalState;
	}

	public String getOriginalZip() {
		return originalZip;
	}

	public void setOriginalZip(String originalZip) {
		this.originalZip = originalZip;
	}

	public String getOriginalLatitude() {
		return originalLatitude;
	}

	public void setOriginalLatitude(String originalLatitude) {
		this.originalLatitude = originalLatitude;
	}

	public String getOriginalLongitude() {
		return originalLongitude;
	}

	public void setOriginalLongitude(String originalLongitude) {
		this.originalLongitude = originalLongitude;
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

	public String getTransitDistrictCode() {
		return transitDistrictCode;
	}

	public void setTransitDistrictCode(String transitDistrictCode) {
		this.transitDistrictCode = transitDistrictCode;
	}

	public String getNormalizedAddress() {
		return normalizedAddress;
	}

	public void setNormalizedAddress(String normalizedAddress) {
		this.normalizedAddress = normalizedAddress;
	}

	public String getNormalizedAddress1() {
		return normalizedAddress1;
	}

	public void setNormalizedAddress1(String normalizedAddress1) {
		this.normalizedAddress1 = normalizedAddress1;
	}

	public String getNormalizedAddress2() {
		return normalizedAddress2;
	}

	public void setNormalizedAddress2(String normalizedAddress2) {
		this.normalizedAddress2 = normalizedAddress2;
	}

	public String getNormalizedCity() {
		return normalizedCity;
	}

	public void setNormalizedCity(String normalizedCity) {
		this.normalizedCity = normalizedCity;
	}

	public String getNormalizedState() {
		return normalizedState;
	}

	public void setNormalizedState(String normalizedState) {
		this.normalizedState = normalizedState;
	}

	public String getNormalizedZip() {
		return normalizedZip;
	}

	public void setNormalizedZip(String normalizedZip) {
		this.normalizedZip = normalizedZip;
	}

	public String getNormalizedCountryCode() {
		return normalizedCountryCode;
	}

	public void setNormalizedCountryCode(String normalizedCountryCode) {
		this.normalizedCountryCode = normalizedCountryCode;
	}

	public String getNormalizedLatitude() {
		return normalizedLatitude;
	}

	public void setNormalizedLatitude(String normalizedLatitude) {
		this.normalizedLatitude = normalizedLatitude;
	}

	public String getNormalizedLongitude() {
		return normalizedLongitude;
	}

	public void setNormalizedLongitude(String normalizedLongitude) {
		this.normalizedLongitude = normalizedLongitude;
	}

	public int getAddressPrecision() {
		return addressPrecision;
	}

	public void setAddressPrecision(int addressPrecision) {
		this.addressPrecision = addressPrecision;
	}

	public String getAddressPrecisionMessage() {
		return addressPrecisionMessage;
	}

	public void setAddressPrecisionMessage(String addressPrecisionMessage) {
		this.addressPrecisionMessage = addressPrecisionMessage;
	}

	public String getFaultcode() {
		return faultcode;
	}

	public void setFaultcode(String faultcode) {
		this.faultcode = faultcode;
	}

	public String getFaultstring() {
		return faultstring;
	}

	public void setFaultstring(String faultstring) {
		this.faultstring = faultstring;
	}

	public String getGeocodeStatusCode() {
		return geocodeStatusCode;
	}

	public void setGeocodeStatusCode(String geocodeStatusCode) {
		this.geocodeStatusCode = geocodeStatusCode;
	}

	public String getGeocodeStatusCodeMessage() {
		return geocodeStatusCodeMessage;
	}

	public void setGeocodeStatusCodeMessage(String geocodeStatusCodeMessage) {
		this.geocodeStatusCodeMessage = geocodeStatusCodeMessage;
	}

	public String getHttpStatus() {
		return httpStatus;
	}

	public void setHttpStatus(String httpStatus) {
		this.httpStatus = httpStatus;
	}

	public boolean isGeoCoded() {
		return isGeoCoded;
	}

	public void setGeoCoded(boolean isGeoCoded) {
		this.isGeoCoded = isGeoCoded;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}

	public String getAddressGeocode() {
		return addressGeocode;
	}

	public void setAddressGeocode(String addressGeocode) {
		this.addressGeocode = addressGeocode;
	}

	public String getCountry() {
		return country;
	}

	public void setCountry(String country) {
		this.country = country;
	}

	public String getpSDCode() {
		return pSDCode;
	}

	public void setpSDCode(String pSDCode) {
		this.pSDCode = pSDCode;
	}

	public String getpSDRate() {
		return pSDRate;
	}

	public void setpSDRate(String pSDRate) {
		this.pSDRate = pSDRate;
	}

	public String getLocationCodeFull() {
		return locationCodeFull;
	}

	public void setLocationCodeFull(String locationCodeFull) {
		this.locationCodeFull = locationCodeFull;
	}

}
