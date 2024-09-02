package com.capspay.model.system;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Pr_Tax_Non_Symmetry")
public class NonSymmetryTax implements Serializable {

	private static final long serialVersionUID = 6645214309684350773L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Tax_Non_Symmetry_Id")
	private Integer nonSymmetryTaxId;

	@Column(name = "Tax_Type_Id")
	private Integer taxTypeId;

	@Column(name = "Tax_Type_To_Replace_Id")
	private Integer taxTypeToReplaceId;
	
	@Column(name = "Eor_Id") 
	private Integer eorId;

	@Column(name = "Effective_Date")
	private String effectiveDate;

	@Column(name = "Calc_On")
	private String calculateOn;

	@Column(name = "Calc_By")
	private String calculateBy;

	@Column(name = "Is_Head_Tax")
	private Integer isHeadTax;

	@Column(name = "Is_Allow_EOR_Opt_Out")
	private Integer isAllowEOROptOut;
	
	@Column(name = "Is_Flat")
	private Integer isFlat;

	@Column(name = "Is_Eor_Tax")
	private Integer isEorTax;

	@Column(name = "Is_Billing_Tax")
	private Integer isBillingTax;

	@Column(name = "Is_Exclude_Client")
	private Integer isExcludeClient;

	@Column(name = "Tax_Rate", precision = 9, scale = 6)
	private BigDecimal taxRate;

	@Column(name = "Wage_Min_D", precision = 9, scale = 2)
	private BigDecimal wageMinimumDay;

	@Column(name = "Wage_Min_W", precision = 9, scale = 2)
	private BigDecimal wageMinimumWeek;

	@Column(name = "Wage_Min_Bw", precision = 9, scale = 2)
	private BigDecimal wageMinimumByWeekly;

	@Column(name = "Wage_Min_Sm", precision = 9, scale = 2)
	private BigDecimal wageMinimumSemiMonthly;

	@Column(name = "Wage_Min_M", precision = 9, scale = 2)
	private BigDecimal wageMinimumMonthly;

	@Column(name = "Wage_Min_Q", precision = 9, scale = 2)
	private BigDecimal wageMinimumQuarterly;

	@Column(name = "Wage_Min_Sa", precision = 9, scale = 2)
	private BigDecimal wageMinimumSemiAnnual;

	@Column(name = "Wage_Min_A", precision = 9, scale = 2)
	private BigDecimal wageMinimumAnnual;

	@Column(name = "Wage_Base_D", precision = 9, scale = 2)
	private BigDecimal wageBaseDay;

	@Column(name = "Wage_Base_W", precision = 9, scale = 2)
	private BigDecimal wageBaseWeek;

	@Column(name = "Wage_Base_Bw", precision = 9, scale = 2)
	private BigDecimal wageBaseByWeekly;

	@Column(name = "Wage_Base_Sm", precision = 9, scale = 2)
	private BigDecimal wageBaseSemiMonthly;

	@Column(name = "Wage_Base_M", precision = 9, scale = 2)
	private BigDecimal wageBaseMonthly;

	@Column(name = "Wage_Base_Q", precision = 9, scale = 2)
	private BigDecimal wageBaseQuarterly;

	@Column(name = "Wage_Base_Sa", precision = 9, scale = 2)
	private BigDecimal wageBaseSemiAnnual;

	@Column(name = "Wage_Base_A", precision = 9, scale = 2)
	private BigDecimal wageBaseAnnual;

	@Column(name = "Is_Based_On_Location")
	private Integer isBasedOnLocation;

	@Column(name = "Is_Credit_Fwt")
	private Integer isCreditFWT;

	@Column(name = "Is_Replace_Other_Local_Tax")
	private Integer isReplaceOtherLocalTax;

	@Column(name = "Country")
	private String country;

	@Column(name = "State")
	private String state;

	@Column(name = "Wcomp_Type_Code")
	private String workersCompensationTypeCode;

	@Column(name = "Exclude_Wcomp_Type_Code")
	private String excludeWorkersCompensationTypeCode;

	@Column(name = "Is_Active")
	private Integer isActive;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Is_Based_On_Worked_Hours")
	private Integer isBasedOnWorkedHours;
	
	@Column(name = "Flat_Cap_D", precision = 9, scale = 2)
	private BigDecimal flatCapDaily;
	
	@Column(name = "Flat_Cap_W", precision = 9, scale = 2)
	private BigDecimal flatCapWeekly;
	
	@Column(name = "Flat_Cap_Bw", precision = 9, scale = 2)
	private BigDecimal flatCapBiWeekly;
	
	@Column(name = "Flat_Cap_Sm", precision = 9, scale = 2)
	private BigDecimal flatCapSemiMonthly;
	
	@Column(name = "Flat_Cap_M", precision = 9, scale = 2)
	private BigDecimal flatCapMonthly;
	
	@Column(name = "Flat_Cap_Q", precision = 9, scale = 2)
	private BigDecimal flatCapQuarterly;
	
	@Column(name = "Flat_Cap_Sa", precision = 9, scale = 2)
	private BigDecimal flatCapSemiAnnual;
	
	@Column(name = "Flat_Cap_A", precision = 9, scale = 2)
	private BigDecimal flatCapAnnual;
	
	@Column(name = "Is_Tax_Relief")
	private Integer isTaxRelief;
	
	@Column(name = "Tax_Relief_Rate", precision = 9, scale = 6)
	private BigDecimal taxReliefRate;
	
	@Column(name = "Tax_Relief_Effective_Date")
	private String taxReliefEffectiveDate;
	
	@Column(name = "Is_Calc_On_HF")
	private Integer isCalcOnHandlingFee;
	
	@Column(name = "Is_Tax_Incentive_Only")
	private Integer isTaxIncentiveOnly;
	
	@Column(name = "Is_Calc_On_Exepense")
	private Integer isCalcOnExpense;
    @Column(name = "Is_Calc_On_Invoice_Amount")
	private Integer isCalcOnInvoiceAmount;
	

	public Integer getNonSymmetryTaxId() {
		return nonSymmetryTaxId;
	}

	public void setNonSymmetryTaxId(Integer nonSymmetryTaxId) {
		this.nonSymmetryTaxId = nonSymmetryTaxId;
	}

	public Integer getTaxTypeId() {
		return taxTypeId;
	}

	public Integer getIsBasedOnWorkedHours() {
		return isBasedOnWorkedHours;
	}

	public void setIsBasedOnWorkedHours(Integer isBasedOnWorkedHours) {
		this.isBasedOnWorkedHours = isBasedOnWorkedHours;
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

	public Integer getIsCalcOnInvoiceAmount() {
		return isCalcOnInvoiceAmount;
	}

	public void setIsCalcOnInvoiceAmount(Integer isCalcOnInvoiceAmount) {
		this.isCalcOnInvoiceAmount = isCalcOnInvoiceAmount;
	}
}