package com.capspay.dto.system;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

public class NonSymmetryTaxDto implements Serializable {

	private static final long serialVersionUID = 8244538907723014989L;

	private Integer nonSymmetryTaxId;
	private Integer taxTypeId;
	private Integer taxTypeToReplaceId;
	private Integer eorId;
	private Integer isAllEmployeeTypesExceptCorporation;
	private Integer employeeTypeId;
	private String employeeTypeIdList;
	private String effectiveDate;
	private String calculateOn;
	private String calculateBy;
	private Integer isHeadTax;
	private Integer isAllowEOROptOut;
	private Integer isFlat;
	private Integer isEorTax;
	private Integer isBillingTax;
	private Integer isExcludeClient;
	private BigDecimal taxRate;
	private BigDecimal wageMinimumDay;
	private BigDecimal wageMinimumWeek;
	private BigDecimal wageMinimumByWeekly;
	private BigDecimal wageMinimumSemiMonthly;
	private BigDecimal wageMinimumMonthly;
	private BigDecimal wageMinimumQuarterly;
	private BigDecimal wageMinimumSemiAnnual;
	private BigDecimal wageMinimumAnnual;

	private BigDecimal wageBaseDay;
	private BigDecimal wageBaseWeek;
	private BigDecimal wageBaseByWeekly;
	private BigDecimal wageBaseSemiMonthly;
	private BigDecimal wageBaseMonthly;
	private BigDecimal wageBaseQuarterly;
	private BigDecimal wageBaseSemiAnnual;
	private BigDecimal wageBaseAnnual;

	private Integer isBasedOnLocation;
	private Integer isCreditFWT;
	private Integer isReplaceOtherLocalTax;
	private String country;
	private String state = "";
	private String workersCompensationTypeCode;
	private String excludeWorkersCompensationTypeCode;
	private Integer isActive;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime = new Date();
	private Integer updateUser;

	private Integer currentTaxTypeId;
	private Integer currentTaxTypeToReplaceId;
	private String taxTypeDescription;
	private String taxType;
	private String replaceTaxType;
	private String corpCode;
	private String employeeType;
	private String userId;
	private Integer isBasedOnWorkedHours;
	
	private BigDecimal flatCapDaily;
	private BigDecimal flatCapWeekly;
	private BigDecimal flatCapBiWeekly;
	private BigDecimal flatCapSemiMonthly;
	private BigDecimal flatCapMonthly;
	private BigDecimal flatCapQuarterly;
	private BigDecimal flatCapSemiAnnual;
	private BigDecimal flatCapAnnual;

	private List<NonSymmetryTaxEmployeeTypeDto> nonSymmetryTaxEmployeeTypeDtoList;
	private List<NonSymmetryTaxClientDto> nonSymmetryTaxClientDtoList;
	private List<NonSymmetryTaxCitizenStatusDto> nonSymmetryTaxCitizenStatusDtoList;
	
	private Integer isTaxRelief;
	private BigDecimal taxReliefRate;
	private String taxReliefEffectiveDate;
	private Integer isCalcOnHandlingFee;
	private Integer isTaxIncentiveOnly;
	private Integer isCalcOnExpense;

	private String citizenStatus;

	private String citizenStatusList;

	private String citizenStatusDescList;

	private Integer isCalcOnInvoiceAmount;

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

	public Integer getNonSymmetryTaxId() {
		return nonSymmetryTaxId;
	}

	public void setNonSymmetryTaxId(Integer nonSymmetryTaxId) {
		this.nonSymmetryTaxId = nonSymmetryTaxId;
	}

	public Integer getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Integer taxTypeId) {
		this.taxTypeId = taxTypeId;
	}

	public Integer getTaxTypeToReplaceId() {
		return taxTypeToReplaceId;
	}

	public void setTaxTypeToReplaceId(Integer taxTypeToReplaceId) {
		this.taxTypeToReplaceId = taxTypeToReplaceId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public Integer getIsAllEmployeeTypesExceptCorporation() {
		return isAllEmployeeTypesExceptCorporation;
	}

	public void setIsAllEmployeeTypesExceptCorporation(
			Integer isAllEmployeeTypesExceptCorporation) {
		this.isAllEmployeeTypesExceptCorporation = isAllEmployeeTypesExceptCorporation;
	}

	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}

	public void setEmployeeTypeId(Integer employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}

	public String getEmployeeTypeIdList() {
		return employeeTypeIdList;
	}

	public void setEmployeeTypeIdList(String employeeTypeIdList) {
		this.employeeTypeIdList = employeeTypeIdList;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public String getCalculateOn() {
		return calculateOn;
	}

	public void setCalculateOn(String calculateOn) {
		this.calculateOn = calculateOn;
	}

	public String getCalculateBy() {
		return calculateBy;
	}

	public void setCalculateBy(String calculateBy) {
		this.calculateBy = calculateBy;
	}

	public Integer getIsHeadTax() {
		return isHeadTax;
	}

	public void setIsHeadTax(Integer isHeadTax) {
		this.isHeadTax = isHeadTax;
	}

	public Integer getIsAllowEOROptOut() {
		return isAllowEOROptOut;
	}

	public void setIsAllowEOROptOut(Integer isAllowEOROptOut) {
		this.isAllowEOROptOut = isAllowEOROptOut;
	}

	public Integer getIsFlat() {
		return isFlat;
	}

	public void setIsFlat(Integer isFlat) {
		this.isFlat = isFlat;
	}

	public Integer getIsEorTax() {
		return isEorTax;
	}

	public void setIsEorTax(Integer isEorTax) {
		this.isEorTax = isEorTax;
	}

	public Integer getIsBillingTax() {
		return isBillingTax;
	}

	public void setIsBillingTax(Integer isBillingTax) {
		this.isBillingTax = isBillingTax;
	}

	public Integer getIsExcludeClient() {
		return isExcludeClient;
	}

	public void setIsExcludeClient(Integer isExcludeClient) {
		this.isExcludeClient = isExcludeClient;
	}

	public BigDecimal getTaxRate() {
		return taxRate;
	}

	public void setTaxRate(BigDecimal taxRate) {
		this.taxRate = taxRate;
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

	public Integer getIsBasedOnLocation() {
		return isBasedOnLocation;
	}

	public void setIsBasedOnLocation(Integer isBasedOnLocation) {
		this.isBasedOnLocation = isBasedOnLocation;
	}

	public Integer getIsCreditFWT() {
		return isCreditFWT;
	}

	public void setIsCreditFWT(Integer isCreditFWT) {
		this.isCreditFWT = isCreditFWT;
	}

	public Integer getIsReplaceOtherLocalTax() {
		return isReplaceOtherLocalTax;
	}

	public void setIsReplaceOtherLocalTax(Integer isReplaceOtherLocalTax) {
		this.isReplaceOtherLocalTax = isReplaceOtherLocalTax;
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

	public String getWorkersCompensationTypeCode() {
		return workersCompensationTypeCode;
	}

	public void setWorkersCompensationTypeCode(
			String workersCompensationTypeCode) {
		this.workersCompensationTypeCode = workersCompensationTypeCode;
	}

	public String getExcludeWorkersCompensationTypeCode() {
		return excludeWorkersCompensationTypeCode;
	}

	public void setExcludeWorkersCompensationTypeCode(
			String excludeWorkersCompensationTypeCode) {
		this.excludeWorkersCompensationTypeCode = excludeWorkersCompensationTypeCode;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getCurrentTaxTypeId() {
		return currentTaxTypeId;
	}

	public void setCurrentTaxTypeId(Integer currentTaxTypeId) {
		this.currentTaxTypeId = currentTaxTypeId;
	}

	public Integer getCurrentTaxTypeToReplaceId() {
		return currentTaxTypeToReplaceId;
	}

	public void setCurrentTaxTypeToReplaceId(Integer currentTaxTypeToReplaceId) {
		this.currentTaxTypeToReplaceId = currentTaxTypeToReplaceId;
	}

	public String getTaxTypeDescription() {
		return taxTypeDescription;
	}

	public void setTaxTypeDescription(String taxTypeDescription) {
		this.taxTypeDescription = taxTypeDescription;
	}

	public String getTaxType() {
		return taxType;
	}

	public void setTaxType(String taxType) {
		this.taxType = taxType;
	}

	public String getReplaceTaxType() {
		return replaceTaxType;
	}

	public void setReplaceTaxType(String replaceTaxType) {
		this.replaceTaxType = replaceTaxType;
	}

	public String getCorpCode() {
		return corpCode;
	}

	public void setCorpCode(String corpCode) {
		this.corpCode = corpCode;
	}

	public String getEmployeeType() {
		return employeeType;
	}

	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public List<NonSymmetryTaxEmployeeTypeDto> getNonSymmetryTaxEmployeeTypeDtoList() {
		return nonSymmetryTaxEmployeeTypeDtoList;
	}

	public void setNonSymmetryTaxEmployeeTypeDtoList(List<NonSymmetryTaxEmployeeTypeDto> nonSymmetryTaxEmployeeTypeDtoList) {
		this.nonSymmetryTaxEmployeeTypeDtoList = nonSymmetryTaxEmployeeTypeDtoList;
	}

	public List<NonSymmetryTaxClientDto> getNonSymmetryTaxClientDtoList() {
		return nonSymmetryTaxClientDtoList;
	}

	public void setNonSymmetryTaxClientDtoList(List<NonSymmetryTaxClientDto> nonSymmetryTaxClientDtoList) {
		this.nonSymmetryTaxClientDtoList = nonSymmetryTaxClientDtoList;
	}

	public Integer getIsBasedOnWorkedHours() {
		return isBasedOnWorkedHours;
	}

	public void setIsBasedOnWorkedHours(Integer isBasedOnWorkedHours) {
		this.isBasedOnWorkedHours = isBasedOnWorkedHours;
	}

	public Integer getIsTaxRelief() {
		return isTaxRelief;
	}

	public void setIsTaxRelief(Integer isTaxRelief) {
		this.isTaxRelief = isTaxRelief;
	}

	public BigDecimal getTaxReliefRate() {
		return taxReliefRate;
	}

	public void setTaxReliefRate(BigDecimal taxReliefRate) {
		this.taxReliefRate = taxReliefRate;
	}

	public String getTaxReliefEffectiveDate() {
		return taxReliefEffectiveDate;
	}

	public void setTaxReliefEffectiveDate(String taxReliefEffectiveDate) {
		this.taxReliefEffectiveDate = taxReliefEffectiveDate;
	}

	public Integer getIsCalcOnHandlingFee() {
		return isCalcOnHandlingFee;
	}

	public void setIsCalcOnHandlingFee(Integer isCalcOnHandlingFee) {
		this.isCalcOnHandlingFee = isCalcOnHandlingFee;
	}

	public Integer getIsTaxIncentiveOnly() {
		return isTaxIncentiveOnly;
	}

	public void setIsTaxIncentiveOnly(Integer isTaxIncentiveOnly) {
		this.isTaxIncentiveOnly = isTaxIncentiveOnly;
	}

	public Integer getIsCalcOnExpense() {
		return isCalcOnExpense;
	}

	public void setIsCalcOnExpense(Integer isCalcOnExpense) {
		this.isCalcOnExpense = isCalcOnExpense;
	}

	public String getCitizenStatus() {
		return citizenStatus;
	}

	public void setCitizenStatus(String citizenStatus) {
		this.citizenStatus = citizenStatus;
	}

	public List<NonSymmetryTaxCitizenStatusDto> getNonSymmetryTaxCitizenStatusDtoList() {
		return nonSymmetryTaxCitizenStatusDtoList;
	}

	public void setNonSymmetryTaxCitizenStatusDtoList(List<NonSymmetryTaxCitizenStatusDto> nonSymmetryTaxCitizenStatusDtoList) {
		this.nonSymmetryTaxCitizenStatusDtoList = nonSymmetryTaxCitizenStatusDtoList;
	}

	public String getCitizenStatusList() {
		return citizenStatusList;
	}

	public void setCitizenStatusList(String citizenStatusList) {
		this.citizenStatusList = citizenStatusList;
	}

	public String getCitizenStatusDescList() {
		return citizenStatusDescList;
	}

	public void setCitizenStatusDescList(String citizenStatusDescList) {
		this.citizenStatusDescList = citizenStatusDescList;
	}

	public Integer getIsCalcOnInvoiceAmount() {
		return isCalcOnInvoiceAmount;
	}

	public void setIsCalcOnInvoiceAmount(Integer isCalcOnInvoiceAmount) {
		this.isCalcOnInvoiceAmount = isCalcOnInvoiceAmount;
	}
}