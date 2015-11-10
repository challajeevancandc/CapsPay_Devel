package com.capspay.model.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.OneToMany;
import javax.persistence.Table;


@NamedQueries({
	@NamedQuery(name="FeeType.getFeeTypeList" , 
	                      query="SELECT f FROM FeeType f WHERE f.deleted = 0 ORDER BY f.feeType "),
    @NamedQuery(name="FeeType.getFeeTypeCount" , 
	                      query="SELECT COUNT(f.feeTypeId) FROM FeeType f WHERE f.deleted = 0 ")  	    
})

@Entity
@Table(name = "cf_fee_type")
public class FeeType implements Serializable {

	private static final long serialVersionUID = 8612523731895071205L;
	
	public static final String GET_FEE_TYPE_LIST = "FeeType.getFeeTypeList";
	public static final String GET_FEE_TYPE_COUNT = "FeeType.getFeeTypeCount";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idfee_type")
	private Long feeTypeId;
	
	@Column(name = "fee_type")
	private String feeType;
	
	@Column(name = "description")
	private String description;
	
	@Column(name = "acct_id")
	private String accountId;
	
	@Column(name = "is_gl_breakdown")
	private Integer isGlBreakdown;
	
	@Column(name = "rate")
	private BigDecimal rate;
	
	@Column(name = "ratetype")
	private String rateType;
	
	@Column(name = "employee_type")
	private String employeeType;
	
	@Column(name = "idoverhead_type")
	private Long overheadTypeId;
	
	@Column(name = "idOverhead_type_cc")
	private Long costCodeOverheadTypeId;
	
	@Column(name = "idOverhead_type_uf")
	private Long uploadFilesOverheadTypeId;
	
	@Column(name = "idContract")
	private Long contractId;
	
	@Column(name = "idUnionLocal")
	private Long unionLocalId;
	
	@Column(name = "is_based_on_wcomp")
	private Integer isBasedOnWorkersCompensationType;
	
	@Column(name = "is_exclude_wcomp")
	private Integer isExcludeWorkersCompensationType;
	
	@Column(name = "is_replace_billing_taxes")
	private Integer isReplaceBillingTaxes;
	
	@Column(name = "is_based_on_location")
	private Integer isBasedOnLocation;
	
	@Column(name = "is_calc_on_gross_taxable")
	private Integer isCalculateOnTaxableGross;
	
	@Column(name = "is_calc_on_gross_nontaxable")
	private Integer isCalculateOnNonTaxableGross;
	
	@Column(name = "is_calc_on_expense_taxable")
	private Integer isCalculateOnTaxableExpenses;
	
	@Column(name = "is_calc_on_expense_nontaxable")
	private Integer isCalculateOnNonTaxableExpenses;
	
	@Column(name = "is_calc_on_fringes")
	private Integer isCalculateOnFringes;
	
	@Column(name = "is_calc_on_wcomp")
	private Integer isCalculateOnWorkersCompensation;
	
	@Column(name = "is_calc_on_taxes")
	private Integer isCalculateOnTaxes;
	
	@Column(name = "is_calc_on_invoice_total")
	private Integer isCalculateOnInvoiceTotal;
	
	@Column(name = "is_allow_for_batch")
	private Integer isAllowForBatch;
	
	@Column(name = "status")
	private String status;
	
	@Column(name = "not_before_client_total_gross")
	private BigDecimal notBeforeClientTotalGross;
	
	@Column(name = "not_before_client_payroll_weeks")
	private Integer notBeforeClientPayrollWeeks;
	
	@Column(name = "not_before_pay_date")
	private String notBeforePayDate;
	
	@Column(name = "min_invoice_amt")
	private BigDecimal minInvoiceAmount;
	
	@Column(name = "min_person_invoice_amt")
	private BigDecimal minPersonInvoiceAmount;
	
	@Column(name = "cap_person_invoice_amt")
	private BigDecimal capPersonInvoiceAmount;
	
	@Column(name = "min_person_day_invoice_amt")
	private BigDecimal minPersonDayInvoiceAmount;
	
	@Column(name = "cap_person_day_invoice_amt")
	private BigDecimal capPersonDayInvoiceAmount;
	
	@Column(name = "min_person_period_invoice_amt")
	private BigDecimal minPersonPeriodInvoiceAmount;
	
	@Column(name = "cap_person_period_invoice_amt")
	private BigDecimal capPersonPeriodInvoiceAmount;
	
	@Column(name = "cap_total_invoice_amt")
	private BigDecimal capTotalInvoiceAmount;
	
	@Column(name = "cap_ytd_limit_amt")
	private BigDecimal capPersonYTDAmount;
	
	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;
	
	@Column(name = "update_count")
	private Integer updateCount = 0;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();
	
	@Column(name = "update_user")
	private Long updateUser;
	
	@OneToMany(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name="idfee_type")
	List<FeeWorkersCompensation> feeWorkersCompensationsList;

	public Long getFeeTypeId() {
		return feeTypeId;
	}

	public void setFeeTypeId(Long feeTypeId) {
		this.feeTypeId = feeTypeId;
	}

	public String getFeeType() {
		return feeType;
	}

	public void setFeeType(String feeType) {
		this.feeType = feeType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getAccountId() {
		return accountId;
	}

	public void setAccountId(String accountId) {
		this.accountId = accountId;
	}

	public Integer getIsGlBreakdown() {
		return isGlBreakdown;
	}

	public void setIsGlBreakdown(Integer isGlBreakdown) {
		this.isGlBreakdown = isGlBreakdown;
	}

	public BigDecimal getRate() {
		return rate;
	}

	public void setRate(BigDecimal rate) {
		this.rate = rate;
	}

	public String getRateType() {
		return rateType;
	}

	public void setRateType(String rateType) {
		this.rateType = rateType;
	}

	public String getEmployeeType() {
		return employeeType;
	}

	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}

	public Long getOverheadTypeId() {
		return overheadTypeId;
	}

	public void setOverheadTypeId(Long overheadTypeId) {
		this.overheadTypeId = overheadTypeId;
	}

	public Long getCostCodeOverheadTypeId() {
		return costCodeOverheadTypeId;
	}

	public void setCostCodeOverheadTypeId(Long costCodeOverheadTypeId) {
		this.costCodeOverheadTypeId = costCodeOverheadTypeId;
	}

	public Long getUploadFilesOverheadTypeId() {
		return uploadFilesOverheadTypeId;
	}

	public void setUploadFilesOverheadTypeId(Long uploadFilesOverheadTypeId) {
		this.uploadFilesOverheadTypeId = uploadFilesOverheadTypeId;
	}

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
		this.contractId = contractId;
	}

	public Long getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Long unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public Integer getIsBasedOnWorkersCompensationType() {
		return isBasedOnWorkersCompensationType;
	}

	public void setIsBasedOnWorkersCompensationType(
			Integer isBasedOnWorkersCompensationType) {
		this.isBasedOnWorkersCompensationType = isBasedOnWorkersCompensationType;
	}

	public Integer getIsExcludeWorkersCompensationType() {
		return isExcludeWorkersCompensationType;
	}

	public void setIsExcludeWorkersCompensationType(
			Integer isExcludeWorkersCompensationType) {
		this.isExcludeWorkersCompensationType = isExcludeWorkersCompensationType;
	}

	public Integer getIsReplaceBillingTaxes() {
		return isReplaceBillingTaxes;
	}

	public void setIsReplaceBillingTaxes(Integer isReplaceBillingTaxes) {
		this.isReplaceBillingTaxes = isReplaceBillingTaxes;
	}

	public Integer getIsBasedOnLocation() {
		return isBasedOnLocation;
	}

	public void setIsBasedOnLocation(Integer isBasedOnLocation) {
		this.isBasedOnLocation = isBasedOnLocation;
	}

	public Integer getIsCalculateOnTaxableGross() {
		return isCalculateOnTaxableGross;
	}

	public void setIsCalculateOnTaxableGross(Integer isCalculateOnTaxableGross) {
		this.isCalculateOnTaxableGross = isCalculateOnTaxableGross;
	}

	public Integer getIsCalculateOnNonTaxableGross() {
		return isCalculateOnNonTaxableGross;
	}

	public void setIsCalculateOnNonTaxableGross(Integer isCalculateOnNonTaxableGross) {
		this.isCalculateOnNonTaxableGross = isCalculateOnNonTaxableGross;
	}

	public Integer getIsCalculateOnTaxableExpenses() {
		return isCalculateOnTaxableExpenses;
	}

	public void setIsCalculateOnTaxableExpenses(Integer isCalculateOnTaxableExpenses) {
		this.isCalculateOnTaxableExpenses = isCalculateOnTaxableExpenses;
	}

	public Integer getIsCalculateOnNonTaxableExpenses() {
		return isCalculateOnNonTaxableExpenses;
	}

	public void setIsCalculateOnNonTaxableExpenses(
			Integer isCalculateOnNonTaxableExpenses) {
		this.isCalculateOnNonTaxableExpenses = isCalculateOnNonTaxableExpenses;
	}

	public Integer getIsCalculateOnFringes() {
		return isCalculateOnFringes;
	}

	public void setIsCalculateOnFringes(Integer isCalculateOnFringes) {
		this.isCalculateOnFringes = isCalculateOnFringes;
	}

	public Integer getIsCalculateOnWorkersCompensation() {
		return isCalculateOnWorkersCompensation;
	}

	public void setIsCalculateOnWorkersCompensation(
			Integer isCalculateOnWorkersCompensation) {
		this.isCalculateOnWorkersCompensation = isCalculateOnWorkersCompensation;
	}

	public Integer getIsCalculateOnTaxes() {
		return isCalculateOnTaxes;
	}

	public void setIsCalculateOnTaxes(Integer isCalculateOnTaxes) {
		this.isCalculateOnTaxes = isCalculateOnTaxes;
	}

	public Integer getIsCalculateOnInvoiceTotal() {
		return isCalculateOnInvoiceTotal;
	}

	public void setIsCalculateOnInvoiceTotal(Integer isCalculateOnInvoiceTotal) {
		this.isCalculateOnInvoiceTotal = isCalculateOnInvoiceTotal;
	}

	public Integer getIsAllowForBatch() {
		return isAllowForBatch;
	}

	public void setIsAllowForBatch(Integer isAllowForBatch) {
		this.isAllowForBatch = isAllowForBatch;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public BigDecimal getNotBeforeClientTotalGross() {
		return notBeforeClientTotalGross;
	}

	public void setNotBeforeClientTotalGross(BigDecimal notBeforeClientTotalGross) {
		this.notBeforeClientTotalGross = notBeforeClientTotalGross;
	}

	public Integer getNotBeforeClientPayrollWeeks() {
		return notBeforeClientPayrollWeeks;
	}

	public void setNotBeforeClientPayrollWeeks(Integer notBeforeClientPayrollWeeks) {
		this.notBeforeClientPayrollWeeks = notBeforeClientPayrollWeeks;
	}

	public String getNotBeforePayDate() {
		return notBeforePayDate;
	}

	public void setNotBeforePayDate(String notBeforePayDate) {
		this.notBeforePayDate = notBeforePayDate;
	}

	public BigDecimal getMinInvoiceAmount() {
		return minInvoiceAmount;
	}

	public void setMinInvoiceAmount(BigDecimal minInvoiceAmount) {
		this.minInvoiceAmount = minInvoiceAmount;
	}

	public BigDecimal getMinPersonInvoiceAmount() {
		return minPersonInvoiceAmount;
	}

	public void setMinPersonInvoiceAmount(BigDecimal minPersonInvoiceAmount) {
		this.minPersonInvoiceAmount = minPersonInvoiceAmount;
	}

	public BigDecimal getCapPersonInvoiceAmount() {
		return capPersonInvoiceAmount;
	}

	public void setCapPersonInvoiceAmount(BigDecimal capPersonInvoiceAmount) {
		this.capPersonInvoiceAmount = capPersonInvoiceAmount;
	}

	public BigDecimal getMinPersonDayInvoiceAmount() {
		return minPersonDayInvoiceAmount;
	}

	public void setMinPersonDayInvoiceAmount(BigDecimal minPersonDayInvoiceAmount) {
		this.minPersonDayInvoiceAmount = minPersonDayInvoiceAmount;
	}

	public BigDecimal getCapPersonDayInvoiceAmount() {
		return capPersonDayInvoiceAmount;
	}

	public void setCapPersonDayInvoiceAmount(BigDecimal capPersonDayInvoiceAmount) {
		this.capPersonDayInvoiceAmount = capPersonDayInvoiceAmount;
	}

	public BigDecimal getMinPersonPeriodInvoiceAmount() {
		return minPersonPeriodInvoiceAmount;
	}

	public void setMinPersonPeriodInvoiceAmount(
			BigDecimal minPersonPeriodInvoiceAmount) {
		this.minPersonPeriodInvoiceAmount = minPersonPeriodInvoiceAmount;
	}

	public BigDecimal getCapPersonPeriodInvoiceAmount() {
		return capPersonPeriodInvoiceAmount;
	}

	public void setCapPersonPeriodInvoiceAmount(
			BigDecimal capPersonPeriodInvoiceAmount) {
		this.capPersonPeriodInvoiceAmount = capPersonPeriodInvoiceAmount;
	}

	public BigDecimal getCapTotalInvoiceAmount() {
		return capTotalInvoiceAmount;
	}

	public void setCapTotalInvoiceAmount(BigDecimal capTotalInvoiceAmount) {
		this.capTotalInvoiceAmount = capTotalInvoiceAmount;
	}

	public BigDecimal getCapPersonYTDAmount() {
		return capPersonYTDAmount;
	}

	public void setCapPersonYTDAmount(BigDecimal capPersonYTDAmount) {
		this.capPersonYTDAmount = capPersonYTDAmount;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public List<FeeWorkersCompensation> getFeeWorkersCompensationsList() {
		return feeWorkersCompensationsList;
	}

	public void setFeeWorkersCompensationsList(List<FeeWorkersCompensation> feeWorkersCompensationsList) {
		this.feeWorkersCompensationsList = feeWorkersCompensationsList;
	}

	
}
