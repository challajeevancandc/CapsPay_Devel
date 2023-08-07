package com.capspay.model.projects;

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
@Table(name = "Cl_Project_Batch_Fee")
public class ProjectBatchFee implements Serializable {

	private static final long serialVersionUID = 5127324855863268926L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Project_Batch_Fee_Id")
	private Integer projectBatchFeeId;
	
	@Column(name = "Project_Id")
	private Integer projectId;
	
	@Column(name = "Fee_Type_Id")
	private Integer feeTypeId;
	
	@Column(name = "Contract_Id")
	private Integer contractId;
	
	@Column(name = "Union_Local_Id")
	private Integer unionLocalId;
	
	@Column(name = "Is_Flat_Fee_For_Batch")
	private Integer isFlatFeeForBatch;
	
	@Column(name = "Is_Default")
	private Integer isDefault;
	
	@Column(name = "Rate", precision = 16, scale = 4)
	private BigDecimal rate;
	
	@Column(name = "Amount", precision = 16, scale = 2)
	private BigDecimal amount;
	
	@Column(name = "Min_Invoice_Amt", precision = 16, scale = 2)
	private BigDecimal minimumInvoiceAmount;
	
	@Column(name = "Min_Person_Invoice_Amt", precision = 16, scale = 2)
	private BigDecimal minimumPersonInvoiceAmount;
	
	@Column(name = "Cap_Person_Invoice_Amt", precision = 16, scale = 2)
	private BigDecimal capPersonInvoiceAmount;
	
	@Column(name = "Min_Person_Day_Invoice_Amt", precision = 16, scale = 2)
	private BigDecimal minimumPersonDayInvoiceAmount;
	
	@Column(name = "cap_person_day_invoice_amt", precision = 16, scale = 2)
	private BigDecimal capPersonDayInvoiceAmount;
	
	@Column(name = "Min_Person_Period_Invoice_Amt", precision = 16, scale = 2)
	private BigDecimal minimumPersonPeriodInvoiceAmount;
	
	@Column(name = "Cap_Person_Period_Invoice_Amt", precision = 16, scale = 2)
	private BigDecimal capPersonPeriodInvoiceAmount;
	
	@Column(name = "Cap_Total_Invoice_Amt", precision = 16, scale = 2)
	private BigDecimal capTotalInvoiceAmount;
	
	@Column(name = "Tk1_Val")
	private String tk1Value;
	
	@Column(name = "Tk2_Val")
	private String tk2Value;
	
	@Column(name = "Tk3_Val")
	private String tk3Value;
	
	@Column(name = "Tk4_Val")
	private String tk4Value;
	
	@Column(name = "Tk5_Val")
	private String tk5Value;
	
	@Column(name = "Tk6_Val")
	private String tk6Value;
	
	@Column(name = "Tk7_Val")
	private String tk7Value;
	
	@Column(name = "Tk8_Val")
	private String tk8Value;
	
	@Column(name = "Tk9_Val")
	private String tk9Value;
	
	@Column(name = "Tk10_Val")
	private String tk10Value;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Created_On")
	private Date createDatetime;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Is_Tech_Fee")
	private Integer isTechFee;
	
	@Column(name = "Tech_Fee_Rate")
	private BigDecimal techFeeRate;
	
	@Column(name = "Effective_Date")
	private String effectiveDate;

	@Column(name = "Expiry_Date")
	private String expiryDate;

	public Integer getProjectBatchFeeId() {
		return projectBatchFeeId;
	}

	public void setProjectBatchFeeId(Integer projectBatchFeeId) {
		this.projectBatchFeeId = projectBatchFeeId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getFeeTypeId() {
		return feeTypeId;
	}

	public void setFeeTypeId(Integer feeTypeId) {
		this.feeTypeId = feeTypeId;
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

	public Integer getIsFlatFeeForBatch() {
		return isFlatFeeForBatch;
	}

	public void setIsFlatFeeForBatch(Integer isFlatFeeForBatch) {
		this.isFlatFeeForBatch = isFlatFeeForBatch;
	}

	public Integer getIsDefault() {
		return isDefault;
	}

	public void setIsDefault(Integer isDefault) {
		this.isDefault = isDefault;
	}

	public BigDecimal getRate() {
		return rate;
	}

	public void setRate(BigDecimal rate) {
		this.rate = rate;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

	public BigDecimal getMinimumInvoiceAmount() {
		return minimumInvoiceAmount;
	}

	public void setMinimumInvoiceAmount(BigDecimal minimumInvoiceAmount) {
		this.minimumInvoiceAmount = minimumInvoiceAmount;
	}

	public BigDecimal getMinimumPersonInvoiceAmount() {
		return minimumPersonInvoiceAmount;
	}

	public void setMinimumPersonInvoiceAmount(BigDecimal minimumPersonInvoiceAmount) {
		this.minimumPersonInvoiceAmount = minimumPersonInvoiceAmount;
	}

	public BigDecimal getCapPersonInvoiceAmount() {
		return capPersonInvoiceAmount;
	}

	public void setCapPersonInvoiceAmount(BigDecimal capPersonInvoiceAmount) {
		this.capPersonInvoiceAmount = capPersonInvoiceAmount;
	}

	public BigDecimal getMinimumPersonDayInvoiceAmount() {
		return minimumPersonDayInvoiceAmount;
	}

	public void setMinimumPersonDayInvoiceAmount(
			BigDecimal minimumPersonDayInvoiceAmount) {
		this.minimumPersonDayInvoiceAmount = minimumPersonDayInvoiceAmount;
	}

	public BigDecimal getCapPersonDayInvoiceAmount() {
		return capPersonDayInvoiceAmount;
	}

	public void setCapPersonDayInvoiceAmount(BigDecimal capPersonDayInvoiceAmount) {
		this.capPersonDayInvoiceAmount = capPersonDayInvoiceAmount;
	}

	public BigDecimal getMinimumPersonPeriodInvoiceAmount() {
		return minimumPersonPeriodInvoiceAmount;
	}

	public void setMinimumPersonPeriodInvoiceAmount(
			BigDecimal minimumPersonPeriodInvoiceAmount) {
		this.minimumPersonPeriodInvoiceAmount = minimumPersonPeriodInvoiceAmount;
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

	public String getTk1Value() {
		return tk1Value;
	}

	public void setTk1Value(String tk1Value) {
		this.tk1Value = tk1Value;
	}

	public String getTk2Value() {
		return tk2Value;
	}

	public void setTk2Value(String tk2Value) {
		this.tk2Value = tk2Value;
	}

	public String getTk3Value() {
		return tk3Value;
	}

	public void setTk3Value(String tk3Value) {
		this.tk3Value = tk3Value;
	}

	public String getTk4Value() {
		return tk4Value;
	}

	public void setTk4Value(String tk4Value) {
		this.tk4Value = tk4Value;
	}

	public String getTk5Value() {
		return tk5Value;
	}

	public void setTk5Value(String tk5Value) {
		this.tk5Value = tk5Value;
	}

	public String getTk6Value() {
		return tk6Value;
	}

	public void setTk6Value(String tk6Value) {
		this.tk6Value = tk6Value;
	}

	public String getTk7Value() {
		return tk7Value;
	}

	public void setTk7Value(String tk7Value) {
		this.tk7Value = tk7Value;
	}

	public String getTk8Value() {
		return tk8Value;
	}

	public void setTk8Value(String tk8Value) {
		this.tk8Value = tk8Value;
	}

	public String getTk9Value() {
		return tk9Value;
	}

	public void setTk9Value(String tk9Value) {
		this.tk9Value = tk9Value;
	}

	public String getTk10Value() {
		return tk10Value;
	}

	public void setTk10Value(String tk10Value) {
		this.tk10Value = tk10Value;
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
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

	public String getExpiryDate() {
		return expiryDate;
	}

	public void setExpiryDate(String expiryDate) {
		this.expiryDate = expiryDate;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}
	
}
