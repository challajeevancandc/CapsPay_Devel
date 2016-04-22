package com.capspay.dto.gtn;

import java.io.Serializable;

public class GtnAddressDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private String addressType;

	private Long eorEmployeeAddressId;

	private String address1;

	private String city;

	private String state;

	private String zip;

	private String country;

	private String addressGeocode;

	private String addressMunicipalitycode;

	private String addressSchoolDistrictcode;

	private String addressTransitDistrictcode;

	public String getAddressType() {
		return addressType;
	}

	public void setAddressType(String addressType) {
		this.addressType = addressType;
	}

	public Long getEorEmployeeAddressId() {
		return eorEmployeeAddressId;
	}

	public void setEorEmployeeAddressId(Long eorEmployeeAddressId) {
		this.eorEmployeeAddressId = eorEmployeeAddressId;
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

	public String getAddressGeocode() {
		return addressGeocode;
	}

	public void setAddressGeocode(String addressGeocode) {
		this.addressGeocode = addressGeocode;
	}

	public String getAddressMunicipalitycode() {
		return addressMunicipalitycode;
	}

	public void setAddressMunicipalitycode(String addressMunicipalitycode) {
		this.addressMunicipalitycode = addressMunicipalitycode;
	}

	public String getAddressSchoolDistrictcode() {
		return addressSchoolDistrictcode;
	}

	public void setAddressSchoolDistrictcode(String addressSchoolDistrictcode) {
		this.addressSchoolDistrictcode = addressSchoolDistrictcode;
	}

	public String getAddressTransitDistrictcode() {
		return addressTransitDistrictcode;
	}

	public void setAddressTransitDistrictcode(String addressTransitDistrictcode) {
		this.addressTransitDistrictcode = addressTransitDistrictcode;
	}

}
