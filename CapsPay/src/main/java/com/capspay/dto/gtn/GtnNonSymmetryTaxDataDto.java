package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnNonSymmetryTaxDataDto implements Serializable {

	private static final long serialVersionUID = -3125775552729085807L;

	private Integer taxTypeId;
	private String taxType;
	private String taxDescription;
	private Integer taxTypeIdToReplace;
	private String replaceTaxType;
	private int isReplaceOtherLocalTax;
	private Integer eorId;
	private Integer clientId;
	private int isAllEmployeeTypesExceptCorp;
	private Integer employeeTypeId;
	private String wcCode;
	private String excludeWcCode;
	private String calculatedOn;
	private String calculatedBy;
	private BigDecimal taxRate;
	private BigDecimal wageBaseDay;
	private BigDecimal wageBaseWeek;
	private BigDecimal wageBaseByWeekly;
	private BigDecimal wageBaseSemiMonthly;
	private BigDecimal wageBaseMonthly;
	private BigDecimal wageBaseQuarterly;
	private BigDecimal wageBaseSemiAnnual;
	private BigDecimal wageBaseAnnual;
	private BigDecimal wageMinimumDay;
	private BigDecimal wageMinimumWeek;
	private BigDecimal wageMinimumByWeekly;
	private BigDecimal wageMinimumSemiMonthly;
	private BigDecimal wageMinimumMonthly;
	private BigDecimal wageMinimumQuarterly;
	private BigDecimal wageMinimumSemiAnnual;
	private BigDecimal wageMinimumAnnual;
	private int isBasedOnLocation;
	private int isCreditFWT;
	private String country;
	private String state;
	private Integer locationId;
	private int locationLevel;
	private String stateCode;
	private String geocode;
	private String city;
	private String zip;
	
	private String locLocalTaxCode;
	private String sutaStateCode;
	private int isEorTax;
	private int isBillingTax;
	private String employeeTypes;
	private int isHeadTax;
	private int isAllowOptOut;
	private Integer isBasedOnWorkedHours;
	
	private BigDecimal flatCapDaily;
	private BigDecimal flatCapWeekly;
	private BigDecimal flatCapBiWeekly;
	private BigDecimal flatCapSemiMonthly;
	private BigDecimal flatCapMonthly;
	private BigDecimal flatCapQuarterly;
	private BigDecimal flatCapSemiAnnual;
	private BigDecimal flatCapAnnual;
	private int isCalcOnHandlingFee;
	private BigDecimal hfByEmpLocation = BigDecimal.ZERO;
	private String citizenStatusList;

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

	public String getTaxDescription() {
		return taxDescription;
	}

	public void setTaxDescription(String taxDescription) {
		this.taxDescription = taxDescription;
	}

	public Integer getTaxTypeIdToReplace() {
		return taxTypeIdToReplace;
	}

	public void setTaxTypeIdToReplace(Integer taxTypeIdToReplace) {
		this.taxTypeIdToReplace = taxTypeIdToReplace;
	}

	public String getReplaceTaxType() {
		return replaceTaxType;
	}

	public void setReplaceTaxType(String replaceTaxType) {
		this.replaceTaxType = replaceTaxType;
	}

	public int getIsReplaceOtherLocalTax() {
		return isReplaceOtherLocalTax;
	}

	public void setIsReplaceOtherLocalTax(int isReplaceOtherLocalTax) {
		this.isReplaceOtherLocalTax = isReplaceOtherLocalTax;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public int getIsAllEmployeeTypesExceptCorp() {
		return isAllEmployeeTypesExceptCorp;
	}

	public void setIsAllEmployeeTypesExceptCorp(int isAllEmployeeTypesExceptCorp) {
		this.isAllEmployeeTypesExceptCorp = isAllEmployeeTypesExceptCorp;
	}

	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}

	public void setEmployeeTypeId(Integer employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}

	public String getWcCode() {
		return wcCode;
	}

	public void setWcCode(String wcCode) {
		this.wcCode = wcCode;
	}

	public String getExcludeWcCode() {
		return excludeWcCode;
	}

	public void setExcludeWcCode(String excludeWcCode) {
		this.excludeWcCode = excludeWcCode;
	}

	public String getCalculatedOn() {
		return calculatedOn;
	}

	public void setCalculatedOn(String calculatedOn) {
		this.calculatedOn = calculatedOn;
	}

	public String getCalculatedBy() {
		return calculatedBy;
	}

	public void setCalculatedBy(String calculatedBy) {
		this.calculatedBy = calculatedBy;
	}

	public BigDecimal getTaxRate() {
		return taxRate;
	}

	public void setTaxRate(BigDecimal taxRate) {
		this.taxRate = taxRate;
	}

	public BigDecimal getWageBaseDay() {
		return wageBaseDay;
	}

	public void setWageBaseDay(BigDecimal wageBaseDay) {
		this.wageBaseDay = wageBaseDay;
	}

	public BigDecimal getWageBaseWeek() {
		return wageBaseWeek;
	}

	public void setWageBaseWeek(BigDecimal wageBaseWeek) {
		this.wageBaseWeek = wageBaseWeek;
	}

	public BigDecimal getWageBaseByWeekly() {
		return wageBaseByWeekly;
	}

	public void setWageBaseByWeekly(BigDecimal wageBaseByWeekly) {
		this.wageBaseByWeekly = wageBaseByWeekly;
	}

	public BigDecimal getWageBaseSemiMonthly() {
		return wageBaseSemiMonthly;
	}

	public void setWageBaseSemiMonthly(BigDecimal wageBaseSemiMonthly) {
		this.wageBaseSemiMonthly = wageBaseSemiMonthly;
	}

	public BigDecimal getWageBaseMonthly() {
		return wageBaseMonthly;
	}

	public void setWageBaseMonthly(BigDecimal wageBaseMonthly) {
		this.wageBaseMonthly = wageBaseMonthly;
	}

	public BigDecimal getWageBaseQuarterly() {
		return wageBaseQuarterly;
	}

	public void setWageBaseQuarterly(BigDecimal wageBaseQuarterly) {
		this.wageBaseQuarterly = wageBaseQuarterly;
	}

	public BigDecimal getWageBaseSemiAnnual() {
		return wageBaseSemiAnnual;
	}

	public void setWageBaseSemiAnnual(BigDecimal wageBaseSemiAnnual) {
		this.wageBaseSemiAnnual = wageBaseSemiAnnual;
	}

	public BigDecimal getWageBaseAnnual() {
		return wageBaseAnnual;
	}

	public void setWageBaseAnnual(BigDecimal wageBaseAnnual) {
		this.wageBaseAnnual = wageBaseAnnual;
	}

	public BigDecimal getWageMinimumDay() {
		return wageMinimumDay;
	}

	public void setWageMinimumDay(BigDecimal wageMinimumDay) {
		this.wageMinimumDay = wageMinimumDay;
	}

	public BigDecimal getWageMinimumWeek() {
		return wageMinimumWeek;
	}

	public void setWageMinimumWeek(BigDecimal wageMinimumWeek) {
		this.wageMinimumWeek = wageMinimumWeek;
	}

	public BigDecimal getWageMinimumByWeekly() {
		return wageMinimumByWeekly;
	}

	public void setWageMinimumByWeekly(BigDecimal wageMinimumByWeekly) {
		this.wageMinimumByWeekly = wageMinimumByWeekly;
	}

	public BigDecimal getWageMinimumSemiMonthly() {
		return wageMinimumSemiMonthly;
	}

	public void setWageMinimumSemiMonthly(BigDecimal wageMinimumSemiMonthly) {
		this.wageMinimumSemiMonthly = wageMinimumSemiMonthly;
	}

	public BigDecimal getWageMinimumMonthly() {
		return wageMinimumMonthly;
	}

	public void setWageMinimumMonthly(BigDecimal wageMinimumMonthly) {
		this.wageMinimumMonthly = wageMinimumMonthly;
	}

	public BigDecimal getWageMinimumQuarterly() {
		return wageMinimumQuarterly;
	}

	public void setWageMinimumQuarterly(BigDecimal wageMinimumQuarterly) {
		this.wageMinimumQuarterly = wageMinimumQuarterly;
	}

	public BigDecimal getWageMinimumSemiAnnual() {
		return wageMinimumSemiAnnual;
	}

	public void setWageMinimumSemiAnnual(BigDecimal wageMinimumSemiAnnual) {
		this.wageMinimumSemiAnnual = wageMinimumSemiAnnual;
	}

	public BigDecimal getWageMinimumAnnual() {
		return wageMinimumAnnual;
	}

	public void setWageMinimumAnnual(BigDecimal wageMinimumAnnual) {
		this.wageMinimumAnnual = wageMinimumAnnual;
	}

	public int getIsBasedOnLocation() {
		return isBasedOnLocation;
	}

	public void setIsBasedOnLocation(int isBasedOnLocation) {
		this.isBasedOnLocation = isBasedOnLocation;
	}

	public int getIsCreditFWT() {
		return isCreditFWT;
	}

	public void setIsCreditFWT(int isCreditFWT) {
		this.isCreditFWT = isCreditFWT;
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

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public int getLocationLevel() {
		return locationLevel;
	}

	public void setLocationLevel(int locationLevel) {
		this.locationLevel = locationLevel;
	}

	public String getStateCode() {
		return stateCode;
	}

	public void setStateCode(String stateCode) {
		this.stateCode = stateCode;
	}

	public String getGeocode() {
		return geocode;
	}

	public void setGeocode(String geocode) {
		this.geocode = geocode;
	}

	public String getCity() {
		return city;
	}

	public void setCity(String city) {
		this.city = city;
	}

	public String getZip() {
		return zip;
	}

	public void setZip(String zip) {
		this.zip = zip;
	}

	public String getLocLocalTaxCode() {
		return locLocalTaxCode;
	}

	public void setLocLocalTaxCode(String locLocalTaxCode) {
		this.locLocalTaxCode = locLocalTaxCode;
	}

	public String getSutaStateCode() {
		return sutaStateCode;
	}

	public void setSutaStateCode(String sutaStateCode) {
		this.sutaStateCode = sutaStateCode;
	}

	public int getIsEorTax() {
		return isEorTax;
	}

	public void setIsEorTax(int isEorTax) {
		this.isEorTax = isEorTax;
	}

	public int getIsBillingTax() {
		return isBillingTax;
	}

	public void setIsBillingTax(int isBillingTax) {
		this.isBillingTax = isBillingTax;
	}

	public String getEmployeeTypes() {
		return employeeTypes;
	}

	public void setEmployeeTypes(String employeeTypes) {
		this.employeeTypes = employeeTypes;
	}

	public int getIsHeadTax() {
		return isHeadTax;
	}

	public void setIsHeadTax(int isHeadTax) {
		this.isHeadTax = isHeadTax;
	}

	public int getIsAllowOptOut() {
		return isAllowOptOut;
	}

	public void setIsAllowOptOut(int isAllowOptOut) {
		this.isAllowOptOut = isAllowOptOut;
	}

	public Integer getIsBasedOnWorkedHours() {
		return isBasedOnWorkedHours;
	}

	public void setIsBasedOnWorkedHours(Integer isBasedOnWorkedHours) {
		this.isBasedOnWorkedHours = isBasedOnWorkedHours;
	}

	public BigDecimal getFlatCapDaily() {
		return flatCapDaily;
	}

	public void setFlatCapDaily(BigDecimal flatCapDaily) {
		this.flatCapDaily = flatCapDaily;
	}

	public BigDecimal getFlatCapWeekly() {
		return flatCapWeekly;
	}

	public void setFlatCapWeekly(BigDecimal flatCapWeekly) {
		this.flatCapWeekly = flatCapWeekly;
	}

	public BigDecimal getFlatCapBiWeekly() {
		return flatCapBiWeekly;
	}

	public void setFlatCapBiWeekly(BigDecimal flatCapBiWeekly) {
		this.flatCapBiWeekly = flatCapBiWeekly;
	}

	public BigDecimal getFlatCapSemiMonthly() {
		return flatCapSemiMonthly;
	}

	public void setFlatCapSemiMonthly(BigDecimal flatCapSemiMonthly) {
		this.flatCapSemiMonthly = flatCapSemiMonthly;
	}

	public BigDecimal getFlatCapMonthly() {
		return flatCapMonthly;
	}

	public void setFlatCapMonthly(BigDecimal flatCapMonthly) {
		this.flatCapMonthly = flatCapMonthly;
	}

	public BigDecimal getFlatCapQuarterly() {
		return flatCapQuarterly;
	}

	public void setFlatCapQuarterly(BigDecimal flatCapQuarterly) {
		this.flatCapQuarterly = flatCapQuarterly;
	}

	public BigDecimal getFlatCapSemiAnnual() {
		return flatCapSemiAnnual;
	}

	public void setFlatCapSemiAnnual(BigDecimal flatCapSemiAnnual) {
		this.flatCapSemiAnnual = flatCapSemiAnnual;
	}

	public BigDecimal getFlatCapAnnual() {
		return flatCapAnnual;
	}

	public void setFlatCapAnnual(BigDecimal flatCapAnnual) {
		this.flatCapAnnual = flatCapAnnual;
	}

	public int getIsCalcOnHandlingFee() {
		return isCalcOnHandlingFee;
	}

	public void setIsCalcOnHandlingFee(int isCalcOnHandlingFee) {
		this.isCalcOnHandlingFee = isCalcOnHandlingFee;
	}

	public BigDecimal getHfByEmpLocation() {
		return hfByEmpLocation;
	}

	public void setHfByEmpLocation(BigDecimal hfByEmpLocation) {
		this.hfByEmpLocation = hfByEmpLocation;
	}

	public String getCitizenStatusList() {
		return citizenStatusList;
	}

	public void setCitizenStatusList(String citizenStatusList) {
		this.citizenStatusList = citizenStatusList;
	}
}
