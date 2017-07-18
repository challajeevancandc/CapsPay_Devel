package com.capspayintegration.dto;

import java.math.BigDecimal;

public class PSDCodeDto {

	private int projectLocationId;
	private String addrLine1;
	private String city;
	private String state;
	private String zip;
	private String psdCode;
	private BigDecimal psdRate;
	private Integer eorEmployeeAddressId;

	public int getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(int projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public String getAddrLine1() {
		return addrLine1;
	}

	public void setAddrLine1(String addrLine1) {
		this.addrLine1 = addrLine1;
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

	public String getPsdCode() {
		return psdCode;
	}

	public void setPsdCode(String psdCode) {
		this.psdCode = psdCode;
	}

	public BigDecimal getPsdRate() {
		return psdRate;
	}

	public void setPsdRate(BigDecimal psdRate) {
		this.psdRate = psdRate;
	}

	public Integer getEorEmployeeAddressId() {
		return eorEmployeeAddressId;
	}

	public void setEorEmployeeAddressId(Integer eorEmployeeAddressId) {
		this.eorEmployeeAddressId = eorEmployeeAddressId;
	}

}
