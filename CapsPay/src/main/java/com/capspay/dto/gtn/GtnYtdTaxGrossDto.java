package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnYtdTaxGrossDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer taxTypeId;
	private String taxType;
	private int isEmployeeTax;
	private int isSupplemental;
	private String country;
	private String state;
	private String geocode;
	private BigDecimal amount = BigDecimal.ZERO;
	private BigDecimal calculatedOn = BigDecimal.ZERO;
	private BigDecimal taxable = BigDecimal.ZERO;
	private Integer eorEmployeeId;
	private String startOfWeek;

	public Integer getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Integer taxTypeId) {
		this.taxTypeId = taxTypeId;
	}

	public String getTaxType() {
		return taxType;
	}

	public void setTaxType(String taxType) {
		this.taxType = taxType;
	}

	public int getIsEmployeeTax() {
		return isEmployeeTax;
	}

	public void setIsEmployeeTax(int isEmployeeTax) {
		this.isEmployeeTax = isEmployeeTax;
	}

	public int getIsSupplemental() {
		return isSupplemental;
	}

	public void setIsSupplemental(int isSupplemental) {
		this.isSupplemental = isSupplemental;
	}

	public String getCountry() {
		return country;
	}

	public void setCountry(String country) {
		this.country = country;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getGeocode() {
		return geocode;
	}

	public void setGeocode(String geocode) {
		this.geocode = geocode;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

	public BigDecimal getCalculatedOn() {
		return calculatedOn;
	}

	public void setCalculatedOn(BigDecimal calculatedOn) {
		this.calculatedOn = calculatedOn;
	}

	public BigDecimal getTaxable() {
		return taxable;
	}

	public void setTaxable(BigDecimal taxable) {
		this.taxable = taxable;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getStartOfWeek() {
		return startOfWeek;
	}

	public void setStartOfWeek(String startOfWeek) {
		this.startOfWeek = startOfWeek;
	}
}
