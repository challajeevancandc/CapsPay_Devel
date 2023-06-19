package com.capspay.model.eor;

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
@Table(name = "Eo_Eor_Employee_W4_Fed")
public class EorEmployeeCurrentW4Federal implements Serializable {

	private static final long serialVersionUID = 363722086748011403L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Employee_W4_Fed_Id")
	private Long eorEmployeeCurrentW4FederalId;
	
	@Column(name = "Eor_Employee_Id")
	private Integer currentW4FedEorEmployeeId;
	
	@Column(name = "Filing_Status")
	private String currentW4FederalFilingStatus;
	
	@Column(name = "Effective_Date")
	private String currentW4FederalEffectiveDate;
	
	@Column(name = "Additional_Wh")
	private BigDecimal currentW4FederalExtraWithholding;
	
	@Column(name = "Is_Fwt_Exempt")
	private Integer currentW4FederalIsFwtExempt;
	
	@Column(name = "Exempt_Expiry")
	private String currentW4FederalExemptExpiry;
	
	@Column(name = "Is_Sui_Res_State")
	private Integer currentW4FederalIsSuiResState;
	
	@Column(name = "Is_Specify_Sui_State")
	private Integer currentW4FederalIsSpecifySuiState;
	
	@Column(name = "Sui_State")
	private String currentW4FederalSuiState;
	
	@Column(name = "Is_Irs_Status_Lock")
	private Integer currentW4FederalIsIrsStatusLock;
	
	@Column(name = "Is_Deleted")
	private Integer currentW4FederalDeleted;
	
	@Column(name = "Update_Count")
	private Integer currentW4FederalUpdateCount;

	@Column(name = "Created_On")
	private Date currentW4FederalCreateDatetime;
	
	@Column(name = "Updated_On")
	private Date currentW4FederalUpdateDatetime;
	
	@Column(name = "Updated_By")
	private Integer currentW4FederalUpdateUser;
	
	@Column(name = "Is_Latest")
	private Integer currentW4FederalIsLatest;
	
	@Column(name = "Is_Current_W4_Federal")
	private Integer isCurrentW4Federal;
	
	@Column(name = "Is_Multiple_Jobs")
	private Integer currentW4FederalIsMultipleJobs;

	@Column(name = "Dependent_Amounts")
	private BigDecimal currentW4FederalDependentAmounts;
	
	@Column(name = "Other_Income")
	private BigDecimal currentW4FederalOtherIncome;
	
	@Column(name = "Deductions")
	private BigDecimal currentW4FederalDeductions;
	
	@Column(name = "Num_Allowances")
    private String currentW4FederalNumAllowances;
	
	@Column(name = "Include_GTL_Income_In_FIT")
    private Integer includeGTLIncomeInFIT;
	
	@Column(name = "Job_Pension_Total")
	private BigDecimal currentW4FederalJobPensionTotal;
	
	@Column(name = "Last_Payroll_Input_Id")
	private Long lastPayrollInputId;

	public Long getEorEmployeeCurrentW4FederalId() {
		return eorEmployeeCurrentW4FederalId;
	}

	public void setEorEmployeeCurrentW4FederalId(Long eorEmployeeCurrentW4FederalId) {
		this.eorEmployeeCurrentW4FederalId = eorEmployeeCurrentW4FederalId;
	}

	public Integer getCurrentW4FedEorEmployeeId() {
		return currentW4FedEorEmployeeId;
	}

	public void setCurrentW4FedEorEmployeeId(Integer currentW4FedEorEmployeeId) {
		this.currentW4FedEorEmployeeId = currentW4FedEorEmployeeId;
	}

	public String getCurrentW4FederalFilingStatus() {
		return currentW4FederalFilingStatus;
	}

	public void setCurrentW4FederalFilingStatus(String currentW4FederalFilingStatus) {
		this.currentW4FederalFilingStatus = currentW4FederalFilingStatus;
	}

	public String getCurrentW4FederalEffectiveDate() {
		return currentW4FederalEffectiveDate;
	}

	public void setCurrentW4FederalEffectiveDate(String currentW4FederalEffectiveDate) {
		this.currentW4FederalEffectiveDate = currentW4FederalEffectiveDate;
	}

	public BigDecimal getCurrentW4FederalExtraWithholding() {
		return currentW4FederalExtraWithholding;
	}

	public void setCurrentW4FederalExtraWithholding(BigDecimal currentW4FederalExtraWithholding) {
		this.currentW4FederalExtraWithholding = currentW4FederalExtraWithholding;
	}

	public Integer getCurrentW4FederalIsFwtExempt() {
		return currentW4FederalIsFwtExempt;
	}

	public void setCurrentW4FederalIsFwtExempt(Integer currentW4FederalIsFwtExempt) {
		this.currentW4FederalIsFwtExempt = currentW4FederalIsFwtExempt;
	}

	public String getCurrentW4FederalExemptExpiry() {
		return currentW4FederalExemptExpiry;
	}

	public void setCurrentW4FederalExemptExpiry(String currentW4FederalExemptExpiry) {
		this.currentW4FederalExemptExpiry = currentW4FederalExemptExpiry;
	}

	public Integer getCurrentW4FederalIsSuiResState() {
		return currentW4FederalIsSuiResState;
	}

	public void setCurrentW4FederalIsSuiResState(Integer currentW4FederalIsSuiResState) {
		this.currentW4FederalIsSuiResState = currentW4FederalIsSuiResState;
	}

	public Integer getCurrentW4FederalIsSpecifySuiState() {
		return currentW4FederalIsSpecifySuiState;
	}

	public void setCurrentW4FederalIsSpecifySuiState(Integer currentW4FederalIsSpecifySuiState) {
		this.currentW4FederalIsSpecifySuiState = currentW4FederalIsSpecifySuiState;
	}

	public String getCurrentW4FederalSuiState() {
		return currentW4FederalSuiState;
	}

	public void setCurrentW4FederalSuiState(String currentW4FederalSuiState) {
		this.currentW4FederalSuiState = currentW4FederalSuiState;
	}

	public Integer getCurrentW4FederalIsIrsStatusLock() {
		return currentW4FederalIsIrsStatusLock;
	}

	public void setCurrentW4FederalIsIrsStatusLock(Integer currentW4FederalIsIrsStatusLock) {
		this.currentW4FederalIsIrsStatusLock = currentW4FederalIsIrsStatusLock;
	}

	public Integer getCurrentW4FederalDeleted() {
		return currentW4FederalDeleted;
	}

	public void setCurrentW4FederalDeleted(Integer currentW4FederalDeleted) {
		this.currentW4FederalDeleted = currentW4FederalDeleted;
	}

	public Integer getCurrentW4FederalUpdateCount() {
		return currentW4FederalUpdateCount;
	}

	public void setCurrentW4FederalUpdateCount(Integer currentW4FederalUpdateCount) {
		this.currentW4FederalUpdateCount = currentW4FederalUpdateCount;
	}

	public Date getCurrentW4FederalCreateDatetime() {
		return currentW4FederalCreateDatetime;
	}

	public void setCurrentW4FederalCreateDatetime(Date currentW4FederalCreateDatetime) {
		this.currentW4FederalCreateDatetime = currentW4FederalCreateDatetime;
	}

	public Date getCurrentW4FederalUpdateDatetime() {
		return currentW4FederalUpdateDatetime;
	}

	public void setCurrentW4FederalUpdateDatetime(Date currentW4FederalUpdateDatetime) {
		this.currentW4FederalUpdateDatetime = currentW4FederalUpdateDatetime;
	}

	public Integer getCurrentW4FederalUpdateUser() {
		return currentW4FederalUpdateUser;
	}

	public void setCurrentW4FederalUpdateUser(Integer currentW4FederalUpdateUser) {
		this.currentW4FederalUpdateUser = currentW4FederalUpdateUser;
	}

	public Integer getCurrentW4FederalIsLatest() {
		return currentW4FederalIsLatest;
	}

	public void setCurrentW4FederalIsLatest(Integer currentW4FederalIsLatest) {
		this.currentW4FederalIsLatest = currentW4FederalIsLatest;
	}

	public Integer getIsCurrentW4Federal() {
		return isCurrentW4Federal;
	}

	public void setIsCurrentW4Federal(Integer isCurrentW4Federal) {
		this.isCurrentW4Federal = isCurrentW4Federal;
	}

	public Integer getCurrentW4FederalIsMultipleJobs() {
		return currentW4FederalIsMultipleJobs;
	}

	public void setCurrentW4FederalIsMultipleJobs(Integer currentW4FederalIsMultipleJobs) {
		this.currentW4FederalIsMultipleJobs = currentW4FederalIsMultipleJobs;
	}

	public BigDecimal getCurrentW4FederalDependentAmounts() {
		return currentW4FederalDependentAmounts;
	}

	public void setCurrentW4FederalDependentAmounts(BigDecimal currentW4FederalDependentAmounts) {
		this.currentW4FederalDependentAmounts = currentW4FederalDependentAmounts;
	}

	public BigDecimal getCurrentW4FederalOtherIncome() {
		return currentW4FederalOtherIncome;
	}

	public void setCurrentW4FederalOtherIncome(BigDecimal currentW4FederalOtherIncome) {
		this.currentW4FederalOtherIncome = currentW4FederalOtherIncome;
	}

	public BigDecimal getCurrentW4FederalDeductions() {
		return currentW4FederalDeductions;
	}

	public void setCurrentW4FederalDeductions(BigDecimal currentW4FederalDeductions) {
		this.currentW4FederalDeductions = currentW4FederalDeductions;
	}

	public String getCurrentW4FederalNumAllowances() {
		return currentW4FederalNumAllowances;
	}

	public void setCurrentW4FederalNumAllowances(String currentW4FederalNumAllowances) {
		this.currentW4FederalNumAllowances = currentW4FederalNumAllowances;
	}

	public Integer getIncludeGTLIncomeInFIT() {
		return includeGTLIncomeInFIT;
	}

	public void setIncludeGTLIncomeInFIT(Integer includeGTLIncomeInFIT) {
		this.includeGTLIncomeInFIT = includeGTLIncomeInFIT;
	}

	public BigDecimal getCurrentW4FederalJobPensionTotal() {
		return currentW4FederalJobPensionTotal;
	}

	public void setCurrentW4FederalJobPensionTotal(BigDecimal currentW4FederalJobPensionTotal) {
		this.currentW4FederalJobPensionTotal = currentW4FederalJobPensionTotal;
	}

	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}
}