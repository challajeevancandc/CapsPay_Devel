package com.capspay.model.setup;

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
@Table(name = "Cf_Fee_Type")
public class FeeType implements Serializable {

	private static final long serialVersionUID = 8612523731895071205L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Fee_Type_Id")
	private Integer feeTypeId;

	@Column(name = "Fee_Type")
	private String feeType;

	@Column(name = "Description")
	private String description;
	
	@Column(name = "Glacct_Id") 
	private Integer accountId;

	@Column(name = "Is_Gl_Breakdown")
	private Integer isGlBreakdown;

	@Column(name = "Rate")
	private BigDecimal rate;

	@Column(name = "Rate_Type")
	private String rateType;

	@Column(name = "Fee_Employee_Type")
	private String employeeType;

	@Column(name = "Overhead_Type_Id")
	private Integer overheadTypeId;

	@Column(name = "Overhead_Type_Cc_Id")
	private Integer costCodeOverheadTypeId;

	@Column(name = "Overhead_Type_Uf_Id")
	private Integer uploadFilesOverheadTypeId;

	@Column(name = "Contract_Id")
	private Integer contractId;

	@Column(name = "Union_Local_Id")
	private Integer unionLocalId;

	@Column(name = "Is_Based_On_Wcomp")
	private Integer isBasedOnWorkersCompensationType;

	@Column(name = "Is_Exclude_Wcomp")
	private Integer isExcludeWorkersCompensationType;

	@Column(name = "Is_Replace_Billing_Taxes")
	private Integer isReplaceBillingTaxes;

	@Column(name = "Is_Based_On_Location")
	private Integer isBasedOnLocation;

	@Column(name = "Is_Calc_On_Gross_Taxable")
	private Integer isCalculateOnTaxableGross;

	@Column(name = "Is_Calc_On_Gross_Nontaxable")
	private Integer isCalculateOnNonTaxableGross;

	@Column(name = "Is_Calc_On_Expense_Taxable")
	private Integer isCalculateOnTaxableExpenses;

	@Column(name = "Is_Calc_On_Expense_Nontaxable")
	private Integer isCalculateOnNonTaxableExpenses;

	@Column(name = "Is_Calc_On_Fringes")
	private Integer isCalculateOnFringes;

	@Column(name = "Is_Calc_On_Wcomp")
	private Integer isCalculateOnWorkersCompensation;

	@Column(name = "Is_Calc_On_Taxes")
	private Integer isCalculateOnTaxes;

	@Column(name = "Is_Calc_On_Invoice_Total")
	private Integer isCalculateOnInvoiceTotal;

	@Column(name = "Is_Allow_For_Batch")
	private Integer isAllowForBatch;

	@Column(name = "Status")
	private String status;

	@Column(name = "Not_Before_Client_Total_Gross")
	private BigDecimal notBeforeClientTotalGross;

	@Column(name = "Not_Before_Client_Payroll_Weeks")
	private Integer notBeforeClientPayrollWeeks;

	@Column(name = "Not_Before_Pay_Date")
	private String notBeforePayDate;

	@Column(name = "Min_Invoice_Amt")
	private BigDecimal minInvoiceAmount;

	@Column(name = "Min_Person_Invoice_Amt")
	private BigDecimal minPersonInvoiceAmount;

	@Column(name = "Cap_Person_Invoice_Amt")
	private BigDecimal capPersonInvoiceAmount;

	@Column(name = "Min_Person_Day_Invoice_Amt")
	private BigDecimal minPersonDayInvoiceAmount;

	@Column(name = "Cap_Person_Day_Invoice_Amt")
	private BigDecimal capPersonDayInvoiceAmount;

	@Column(name = "Min_Person_Period_Invoice_Amt")
	private BigDecimal minPersonPeriodInvoiceAmount;

	@Column(name = "Cap_Person_Period_Invoice_Amt")
	private BigDecimal capPersonPeriodInvoiceAmount;

	@Column(name = "Cap_Total_Invoice_Amt")
	private BigDecimal capTotalInvoiceAmount;

	@Column(name = "Cap_Ytd_Limit_Amt")
	private BigDecimal capPersonYTDAmount;

	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Debit_Glacct_Id")
	private Integer debitGLAccountId;
	
	@Column(name = "Credit_Glacct_Id")
	private Integer creditGLAccountId;
	
	@Column(name = "Caps_sw_rate")
	private BigDecimal capsSWRate;
	
	@Column(name = "Pai_sw_rate")
	private BigDecimal paiSWRate;
	
	@Column(name = "Rebate_Debit_Glacct_Id")
	private Integer rebateDebitGLAccountId;
	
	@Column(name = "Rebate_Credit_Glacct_Id")
	private Integer rebateCreditGLAccountId;
	
	@Column(name = "Is_Tech_Fee")
	private Integer isTechFee;
	
	@Column(name = "Tech_Fee_Rate")
	private BigDecimal techFeeRate;

    @Column(name = "Is_Send_To_AP")
	private Integer isSendToAP;

	@Column(name = "Is_Send_To_AR")
	private Integer isSendToAR;

	public Integer getFeeTypeId() {
		return feeTypeId;
	}

	public void setFeeTypeId(Integer feeTypeId) {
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

	public Integer getAccountId() {
		return accountId;
	}

	public void setAccountId(Integer accountId) {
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

	public Integer getOverheadTypeId() {
		return overheadTypeId;
	}

	public void setOverheadTypeId(Integer overheadTypeId) {
		this.overheadTypeId = overheadTypeId;
	}

	public Integer getCostCodeOverheadTypeId() {
		return costCodeOverheadTypeId;
	}

	public void setCostCodeOverheadTypeId(Integer costCodeOverheadTypeId) {
		this.costCodeOverheadTypeId = costCodeOverheadTypeId;
	}

	public Integer getUploadFilesOverheadTypeId() {
		return uploadFilesOverheadTypeId;
	}

	public void setUploadFilesOverheadTypeId(Integer uploadFilesOverheadTypeId) {
		this.uploadFilesOverheadTypeId = uploadFilesOverheadTypeId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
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

	public void setIsCalculateOnNonTaxableGross(
			Integer isCalculateOnNonTaxableGross) {
		this.isCalculateOnNonTaxableGross = isCalculateOnNonTaxableGross;
	}

	public Integer getIsCalculateOnTaxableExpenses() {
		return isCalculateOnTaxableExpenses;
	}

	public void setIsCalculateOnTaxableExpenses(
			Integer isCalculateOnTaxableExpenses) {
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

	public void setNotBeforeClientTotalGross(
			BigDecimal notBeforeClientTotalGross) {
		this.notBeforeClientTotalGross = notBeforeClientTotalGross;
	}

	public Integer getNotBeforeClientPayrollWeeks() {
		return notBeforeClientPayrollWeeks;
	}

	public void setNotBeforeClientPayrollWeeks(
			Integer notBeforeClientPayrollWeeks) {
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

	public void setMinPersonDayInvoiceAmount(
			BigDecimal minPersonDayInvoiceAmount) {
		this.minPersonDayInvoiceAmount = minPersonDayInvoiceAmount;
	}

	public BigDecimal getCapPersonDayInvoiceAmount() {
		return capPersonDayInvoiceAmount;
	}

	public void setCapPersonDayInvoiceAmount(
			BigDecimal capPersonDayInvoiceAmount) {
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getDebitGLAccountId() {
		return debitGLAccountId;
	}

	public void setDebitGLAccountId(Integer debitGLAccountId) {
		this.debitGLAccountId = debitGLAccountId;
	}

	public Integer getCreditGLAccountId() {
		return creditGLAccountId;
	}

	public void setCreditGLAccountId(Integer creditGLAccountId) {
		this.creditGLAccountId = creditGLAccountId;
	}

	public BigDecimal getCapsSWRate() {
		return capsSWRate;
	}

	public void setCapsSWRate(BigDecimal capsSWRate) {
		this.capsSWRate = capsSWRate;
	}

	public BigDecimal getPaiSWRate() {
		return paiSWRate;
	}

	public void setPaiSWRate(BigDecimal paiSWRate) {
		this.paiSWRate = paiSWRate;
	}

	public Integer getRebateDebitGLAccountId() {
		return rebateDebitGLAccountId;
	}

	public void setRebateDebitGLAccountId(Integer rebateDebitGLAccountId) {
		this.rebateDebitGLAccountId = rebateDebitGLAccountId;
	}

	public Integer getRebateCreditGLAccountId() {
		return rebateCreditGLAccountId;
	}

	public void setRebateCreditGLAccountId(Integer rebateCreditGLAccountId) {
		this.rebateCreditGLAccountId = rebateCreditGLAccountId;
	}

	public Integer getIsTechFee() {
		return isTechFee;
	}

	public void setIsTechFee(Integer isTechFee) {
		this.isTechFee = isTechFee;
	}

	public BigDecimal getTechFeeRate() {
		return techFeeRate;
	}

	public void setTechFeeRate(BigDecimal techFeeRate) {
		this.techFeeRate = techFeeRate;
	}

	public Integer getIsSendToAP() {
		return isSendToAP;
	}

	public void setIsSendToAP(Integer isSendToAP) {
		this.isSendToAP = isSendToAP;
	}

	public Integer getIsSendToAR() {
		return isSendToAR;
	}

	public void setIsSendToAR(Integer isSendToAR) {
		this.isSendToAR = isSendToAR;
	}
}
