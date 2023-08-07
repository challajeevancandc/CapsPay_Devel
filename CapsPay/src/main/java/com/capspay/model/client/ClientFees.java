package com.capspay.model.client;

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
@Table(name = "Cl_Client_Fee")
public class ClientFees implements Serializable {

	private static final long serialVersionUID = -829950669986761403L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Fee_Id")
	private Integer clientFeeId;
	
	@Column(name = "Client_Id")
	private Integer clientId;
	
	@Column(name = "Tk1_Val")
	private String costCode;
		
	@Column(name = "Fee_Type_Id")
	private Integer feeTypeId;
	
	@Column(name = "Min_Invoice_Amt", precision = 16, scale = 2)
	private BigDecimal minimumInvoiceAmount;
	
	@Column(name = "Min_Person_Invoice_Amt", precision = 16, scale = 2)
	private BigDecimal minimumPersonInvoiceAmount;
	
	@Column(name = "Not_Before_Client_Payroll_Weeks")
	private int notBeforeClientPayrollWeeks;
	
	@Column(name = "Not_Before_Client_Total_Gross", precision = 16, scale = 2)
	private BigDecimal notBeforeClientTotalGross;
	
	@Column(name = "Cap_Person_Day_Invoice_Amt", precision = 16, scale = 2)
	private BigDecimal capPersonDayInvoiceAmount;
	
	@Column(name = "Min_Person_Day_Invoice_Amt", precision = 16, scale = 2)
	private BigDecimal minimumPersonDayInvoiceAmount;
	
	@Column(name = "Cap_Person_Period_Invoice_Amt", precision = 16, scale = 2)
	private BigDecimal capPersonPeriodInvoiceAmount;
	
	@Column(name = "Min_Person_Period_Invoice_Amt", precision = 16, scale = 2)
	private BigDecimal minimumPersonPeriodInvoiceAmount;
	
	@Column(name = "Cap_Ytd_Limit_Amt", precision = 16, scale = 2)
	private BigDecimal capPersonYTDAmount;
	
	@Column(name = "Cap_Person_Invoice_Amt", precision = 16, scale = 2)
	private BigDecimal capPersonInvoiceAmount;
	
	@Column(name = "Cap_Total_Invoice_Amt", precision = 16, scale = 2)
	private BigDecimal capTotalInvoiceAmount;
	
	@Column(name = "Rate", precision = 16, scale = 4)
	private BigDecimal rate;
	
	@Column(name = "Is_Default")
	private int isDefault;
	
	@Column(name = "Created_On")
	private Date createDatetime;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Is_Deleted")
	private int deleted;
	
	@Column(name = "Update_Count")
	private int updateCount;
	
	@Column(name = "Updated_By")
	private int updateUser;
	
	@Column(name = "Not_Before_Pay_Date")
	private String notBeforePayDate;
	
	@Column(name = "Rebate_Rate", precision = 16, scale = 4)
	private BigDecimal rebateRate;
	
	@Column(name = "Is_Tech_Fee")
	private int isTechFee;
	
	@Column(name = "Tech_Fee_Rate", precision = 16, scale = 4)
	private BigDecimal techFeeRate;
	
	@Column(name = "Effective_Date")
	private String effectiveDate;

	@Column(name = "Expiry_Date")
	private String expiryDate;

	public Integer getClientFeeId() {
		return clientFeeId;
	}

	public void setClientFeeId(Integer clientFeeId) {
		this.clientFeeId = clientFeeId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getCostCode() {
		return costCode;
	}

	public void setCostCode(String costCode) {
		this.costCode = costCode;
	}

	public Integer getFeeTypeId() {
		return feeTypeId;
	}

	public void setFeeTypeId(Integer feeTypeId) {
		this.feeTypeId = feeTypeId;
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

	public int getNotBeforeClientPayrollWeeks() {
		return notBeforeClientPayrollWeeks;
	}

	public void setNotBeforeClientPayrollWeeks(int notBeforeClientPayrollWeeks) {
		this.notBeforeClientPayrollWeeks = notBeforeClientPayrollWeeks;
	}

	public BigDecimal getNotBeforeClientTotalGross() {
		return notBeforeClientTotalGross;
	}

	public void setNotBeforeClientTotalGross(BigDecimal notBeforeClientTotalGross) {
		this.notBeforeClientTotalGross = notBeforeClientTotalGross;
	}

	public BigDecimal getCapPersonDayInvoiceAmount() {
		return capPersonDayInvoiceAmount;
	}

	public void setCapPersonDayInvoiceAmount(BigDecimal capPersonDayInvoiceAmount) {
		this.capPersonDayInvoiceAmount = capPersonDayInvoiceAmount;
	}

	public BigDecimal getMinimumPersonDayInvoiceAmount() {
		return minimumPersonDayInvoiceAmount;
	}

	public void setMinimumPersonDayInvoiceAmount(BigDecimal minimumPersonDayInvoiceAmount) {
		this.minimumPersonDayInvoiceAmount = minimumPersonDayInvoiceAmount;
	}

	public BigDecimal getCapPersonPeriodInvoiceAmount() {
		return capPersonPeriodInvoiceAmount;
	}

	public void setCapPersonPeriodInvoiceAmount(
			BigDecimal capPersonPeriodInvoiceAmount) {
		this.capPersonPeriodInvoiceAmount = capPersonPeriodInvoiceAmount;
	}

	public BigDecimal getMinimumPersonPeriodInvoiceAmount() {
		return minimumPersonPeriodInvoiceAmount;
	}

	public void setMinimumPersonPeriodInvoiceAmount(BigDecimal minimumPersonPeriodInvoiceAmount) {
		this.minimumPersonPeriodInvoiceAmount = minimumPersonPeriodInvoiceAmount;
	}

	public BigDecimal getCapPersonYTDAmount() {
		return capPersonYTDAmount;
	}

	public void setCapPersonYTDAmount(BigDecimal capPersonYTDAmount) {
		this.capPersonYTDAmount = capPersonYTDAmount;
	}

	public BigDecimal getCapPersonInvoiceAmount() {
		return capPersonInvoiceAmount;
	}

	public void setCapPersonInvoiceAmount(BigDecimal capPersonInvoiceAmount) {
		this.capPersonInvoiceAmount = capPersonInvoiceAmount;
	}

	public BigDecimal getCapTotalInvoiceAmount() {
		return capTotalInvoiceAmount;
	}

	public void setCapTotalInvoiceAmount(BigDecimal capTotalInvoiceAmount) {
		this.capTotalInvoiceAmount = capTotalInvoiceAmount;
	}

	public BigDecimal getRate() {
		return rate;
	}

	public void setRate(BigDecimal rate) {
		this.rate = rate;
	}

	public int getIsDefault() {
		return isDefault;
	}

	public void setIsDefault(int isDefault) {
		this.isDefault = isDefault;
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

	public int getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(int updateUser) {
		this.updateUser = updateUser;
	}

	public String getNotBeforePayDate() {
		return notBeforePayDate;
	}

	public void setNotBeforePayDate(String notBeforePayDate) {
		this.notBeforePayDate = notBeforePayDate;
	}

	public BigDecimal getRebateRate() {
		return rebateRate;
	}

	public void setRebateRate(BigDecimal rebateRate) {
		this.rebateRate = rebateRate;
	}

	public int getIsTechFee() {
		return isTechFee;
	}

	public void setIsTechFee(int isTechFee) {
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