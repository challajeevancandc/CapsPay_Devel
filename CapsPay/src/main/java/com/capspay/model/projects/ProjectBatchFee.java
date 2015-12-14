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
@Table(name = "cl_project_batch_fee")
public class ProjectBatchFee implements Serializable {

	private static final long serialVersionUID = 5127324855863268926L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idproject_batch_fee")
	private Long projectBatchFeeId;
	
	@Column(name = "idProject")
	private Long projectId;
	
	@Column(name = "idFee_type")
	private Long feeTypeId;
	
	@Column(name = "idContract")
	private Long contractId;
	
	@Column(name = "idUnionLocal")
	private Long unionLocalId;
	
	@Column(name = "is_flat_fee_for_batch")
	private Integer isFlatFeeForBatch;
	
	@Column(name = "is_default")
	private Integer isDefault;
	
	@Column(name = "rate", precision = 16, scale = 4)
	private BigDecimal rate;
	
	@Column(name = "amount", precision = 16, scale = 2)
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
	
	@Column(name = "Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "create_datetime")
	private Date createDatetime;
	
	@Column(name = "update_datetime")
	private Date updateDatetime;
	
	@Column(name = "update_user")
	private Long updateUser;

	
	public Long getProjectBatchFeeId() {
		return projectBatchFeeId;
	}

	public void setProjectBatchFeeId(Long projectBatchFeeId) {
		this.projectBatchFeeId = projectBatchFeeId;
	}

	public Long getProjectId() {
		return projectId;
	}

	public void setProjectId(Long projectId) {
		this.projectId = projectId;
	}

	public Long getFeeTypeId() {
		return feeTypeId;
	}

	public void setFeeTypeId(Long feeTypeId) {
		this.feeTypeId = feeTypeId;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
	
}
