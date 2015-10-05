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
@Table(name = "pr_tax_non_symmetry")
public class NonSymmetryTax implements Serializable {
	
	private static final long serialVersionUID = 6645214309684350773L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idtax_non_symmetry")
	private Long nonSymmetryTaxId;
	
	@Column(name = "idTax_type")
	private Long taxTypeId;
	
	@Column(name = "idTax_type_to_replace")
	private Long taxTypeToReplaceId;
	
	@Column(name = "idEor")
	private Long eorId;
	
	@Column(name = "idClient")
	private Long clientId;
	
	@Column(name = "is_all_employee_types_except_corps")
	private int isAllEmployeeTypesExceptCorp = 0;
	
	@Column(name = "idemployee_type")
	private Long employeTypeId;

	@Column(name = "effective_date")
	private Date effectiveDate;
	
	@Column(name = "calc_on")
	private String calculatedOn;
	
	@Column(name = "calc_by")
	private String calculatedBy;
	
	@Column(name = "is_flat")
	private int isFlat = 0;
	
	@Column(name = "is_eor_tax")
	private int isEorTax = 0;
	
	@Column(name = "is_billing_tax")
	private int isBillingTax = 0;
	
	@Column(name = "is_exclude_client")
	private int isExcludeClient = 0;
	
	@Column(name = "tax_rate")
	private BigDecimal taxRate;
	
	@Column(name = "wage_min_d")
	private BigDecimal wageMinimumDay;
	
	@Column(name = "wage_min_w")
	private BigDecimal wageMinimumWeek;
	
	@Column(name = "wage_min_bw")
	private BigDecimal wageMinimumByWeekly;
	
	@Column(name = "wage_min_sm")
	private BigDecimal wageMinimumSemiMonthly;
	
	@Column(name = "wage_min_m")
	private BigDecimal wageMinimumMonthly;
	
	@Column(name = "wage_min_q")
	private BigDecimal wageMinimumQuarterly;
	
	@Column(name = "wage_min_sa")
	private BigDecimal wageMinimumSemiAnnual;
	
	@Column(name = "wage_min_a")
	private BigDecimal wageMinimumAnnual;
	
	@Column(name = "wage_base_d")
	private BigDecimal wageBaseDay;
	
	@Column(name = "wage_base_w")
	private BigDecimal wageBaseWeek;
	
	@Column(name = "wage_base_bw")
	private BigDecimal wageBaseByWeekly;
	
	@Column(name = "wage_base_sm")
	private BigDecimal wageBaseSemiMonthly;
	
	@Column(name = "wage_base_m")
	private BigDecimal wageBaseMonthly;
	
	@Column(name = "wage_base_q")
	private BigDecimal wageBaseQuarterly;
	
	@Column(name = "wage_base_sa")
	private BigDecimal wageBaseSemiAnnual;
	
	@Column(name = "wage_base_a")
	private BigDecimal wageBaseAnnual;
	
	@Column(name = "is_based_on_location")
	private int isBasedOnLocation = 0;
	
	@Column(name = "is_credit_FWT")
	private int isCreditFWT = 0;
	
	@Column(name = "is_replace_other_local_tax")
	private int isReplaceOtherLocalTax = 0;
	
	@Column(name = "country")
	private String country = "US";//Default
	
	@Column(name = "state")
	private String state = "";
	
	@Column(name = "wcomp_type_code")
	private String workersCompTypeCode;
	
	@Column(name = "exclude_wcomp_type_code")
	private String excludeWorkerscompTypeCode;
	
	@Column(name = "is_active")
	private int isActive = 1;//Default
	
	@Column(name = "Deleted")
	private int deleted = 0;
	
	@Column(name = "update_count")
	private int updateCount = 0;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date(); 
	
	@Column(name = "update_user")
	private Integer updateUser;

	public Long getNonSymmetryTaxId() {
		return nonSymmetryTaxId;
	}

	public void setNonSymmetryTaxId(Long nonSymmetryTaxId) {
		this.nonSymmetryTaxId = nonSymmetryTaxId;
	}

	public Long getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Long taxTypeId) {
		this.taxTypeId = taxTypeId;
	}

	public Long getTaxTypeToReplaceId() {
		return taxTypeToReplaceId;
	}

	public void setTaxTypeToReplaceId(Long taxTypeToReplaceId) {
		this.taxTypeToReplaceId = taxTypeToReplaceId;
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
		this.eorId = eorId;
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public int getIsAllEmployeeTypesExceptCorp() {
		return isAllEmployeeTypesExceptCorp;
	}

	public void setIsAllEmployeeTypesExceptCorp(int isAllEmployeeTypesExceptCorp) {
		this.isAllEmployeeTypesExceptCorp = isAllEmployeeTypesExceptCorp;
	}

	public Long getEmployeTypeId() {
		return employeTypeId;
	}

	public void setEmployeTypeId(Long employeTypeId) {
		this.employeTypeId = employeTypeId;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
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

	public int getIsFlat() {
		return isFlat;
	}

	public void setIsFlat(int isFlat) {
		this.isFlat = isFlat;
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

	public int getIsExcludeClient() {
		return isExcludeClient;
	}

	public void setIsExcludeClient(int isExcludeClient) {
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

	public int getIsReplaceOtherLocalTax() {
		return isReplaceOtherLocalTax;
	}

	public void setIsReplaceOtherLocalTax(int isReplaceOtherLocalTax) {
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

	public String getWorkersCompTypeCode() {
		return workersCompTypeCode;
	}

	public void setWorkersCompTypeCode(String workersCompTypeCode) {
		this.workersCompTypeCode = workersCompTypeCode;
	}

	public String getExcludeWorkerscompTypeCode() {
		return excludeWorkerscompTypeCode;
	}

	public void setExcludeWorkerscompTypeCode(String excludeWorkerscompTypeCode) {
		this.excludeWorkerscompTypeCode = excludeWorkerscompTypeCode;
	}

	public int getIsActive() {
		return isActive;
	}

	public void setIsActive(int isActive) {
		this.isActive = isActive;
	}

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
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

}
