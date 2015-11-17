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

	@Column(name = "is_all_employee_types_except_corps")
	private Integer isAllEmployeeTypesExceptCorporation;

	@Column(name = "idemployee_type")
	private Long employeeTypeId;

	@Column(name = "effective_date")
	private String effectiveDate;

	@Column(name = "calc_on")
	private String calculateOn;

	@Column(name = "calc_by")
	private String calculateBy;

	@Column(name = "is_flat")
	private Integer isFlat;

	@Column(name = "is_eor_tax")
	private Integer isEorTax;

	@Column(name = "is_billing_tax")
	private Integer isBillingTax;

	@Column(name = "is_exclude_client")
	private Integer isExcludeClient;

	@Column(name = "tax_rate", precision = 9, scale = 6)
	private BigDecimal taxRate;

	@Column(name = "wage_min_d", precision = 9, scale = 2)
	private BigDecimal wageMinimumDay;

	@Column(name = "wage_min_w", precision = 9, scale = 2)
	private BigDecimal wageMinimumWeek;

	@Column(name = "wage_min_bw", precision = 9, scale = 2)
	private BigDecimal wageMinimumByWeekly;

	@Column(name = "wage_min_sm", precision = 9, scale = 2)
	private BigDecimal wageMinimumSemiMonthly;

	@Column(name = "wage_min_m", precision = 9, scale = 2)
	private BigDecimal wageMinimumMonthly;

	@Column(name = "wage_min_q", precision = 9, scale = 2)
	private BigDecimal wageMinimumQuarterly;

	@Column(name = "wage_min_sa", precision = 9, scale = 2)
	private BigDecimal wageMinimumSemiAnnual;

	@Column(name = "wage_min_a", precision = 9, scale = 2)
	private BigDecimal wageMinimumAnnual;

	@Column(name = "wage_base_d", precision = 9, scale = 2)
	private BigDecimal wageBaseDay;

	@Column(name = "wage_base_w", precision = 9, scale = 2)
	private BigDecimal wageBaseWeek;

	@Column(name = "wage_base_bw", precision = 9, scale = 2)
	private BigDecimal wageBaseByWeekly;

	@Column(name = "wage_base_sm", precision = 9, scale = 2)
	private BigDecimal wageBaseSemiMonthly;

	@Column(name = "wage_base_m", precision = 9, scale = 2)
	private BigDecimal wageBaseMonthly;

	@Column(name = "wage_base_q", precision = 9, scale = 2)
	private BigDecimal wageBaseQuarterly;

	@Column(name = "wage_base_sa", precision = 9, scale = 2)
	private BigDecimal wageBaseSemiAnnual;

	@Column(name = "wage_base_a", precision = 9, scale = 2)
	private BigDecimal wageBaseAnnual;

	@Column(name = "is_based_on_location")
	private Integer isBasedOnLocation;

	@Column(name = "is_credit_FWT")
	private Integer isCreditFWT;

	@Column(name = "is_replace_other_local_tax")
	private Integer isReplaceOtherLocalTax;

	@Column(name = "country")
	private String country;

	@Column(name = "state")
	private String state = "";

	@Column(name = "wcomp_type_code")
	private String workersCompensationTypeCode;

	@Column(name = "exclude_wcomp_type_code")
	private String excludeWorkersCompensationTypeCode;

	@Column(name = "is_active")
	private Integer isActive;

	@Column(name = "Deleted")
	private Integer deleted;

	@Column(name = "update_count")
	private Integer updateCount;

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

	public Integer getIsAllEmployeeTypesExceptCorporation() {
		return isAllEmployeeTypesExceptCorporation;
	}

	public void setIsAllEmployeeTypesExceptCorporation(Integer isAllEmployeeTypesExceptCorporation) {
		this.isAllEmployeeTypesExceptCorporation = isAllEmployeeTypesExceptCorporation;
	}

	public Long getEmployeeTypeId() {
		return employeeTypeId;
	}

	public void setEmployeeTypeId(Long employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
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

	public void setWorkersCompensationTypeCode(String workersCompensationTypeCode) {
		this.workersCompensationTypeCode = workersCompensationTypeCode;
	}

	public String getExcludeWorkersCompensationTypeCode() {
		return excludeWorkersCompensationTypeCode;
	}

	public void setExcludeWorkersCompensationTypeCode(String excludeWorkersCompensationTypeCode) {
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

}
