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
@Table(name = "cl_client_fee")
public class ClientFees implements Serializable {

	private static final long serialVersionUID = -829950669986761403L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idClient_fee")
	private Long clientFeeId;
	
	@Column(name = "idClient")
	private Long clientId;
	
	@Column(name = "tk1_val")
	private String costCode;
		
	@Column(name = "idfee_type")
	private Long feeTypeId;
	
	@Column(name = "min_invoice_amt", precision = 16, scale = 2)
	private BigDecimal minimumInvoiceAmount;
	
	@Column(name = "min_person_invoice_amt", precision = 16, scale = 2)
	private BigDecimal minimumPersonInvoiceAmount;
	
	@Column(name = "not_before_client_payroll_weeks")
	private int notBeforeClientPayrollWeeks;
	
	@Column(name = "not_before_client_total_gross", precision = 16, scale = 2)
	private BigDecimal notBeforeClientTotalGross;
	
	@Column(name = "cap_person_day_invoice_amt", precision = 16, scale = 2)
	private BigDecimal capPersonDayInvoiceAmt;
	
	@Column(name = "min_person_day_invoice_amt", precision = 16, scale = 2)
	private BigDecimal minimumPersonDayInvoiceAmount;
	
	@Column(name = "cap_person_period_invoice_amt", precision = 16, scale = 2)
	private BigDecimal capPersonPeriodInvoiceAmount;
	
	@Column(name = "min_person_period_invoice_amt", precision = 16, scale = 2)
	private BigDecimal minimumPersonPeriodInvoiceAmount;
	
	@Column(name = "cap_ytd_limit_amt", precision = 16, scale = 2)
	private BigDecimal capPersonYTDAmount;
	
	@Column(name = "cap_person_invoice_amt", precision = 16, scale = 2)
	private BigDecimal capPersonInvoiceAmount;
	
	@Column(name = "cap_total_invoice_amt", precision = 16, scale = 2)
	private BigDecimal capTotalInvoiceAmount;
	
	@Column(name = "rate", precision = 16, scale = 4)
	private BigDecimal rate;
	
	@Column(name = "is_default")
	private int isDefault;
	
	@Column(name = "create_datetime")
	private Date createDatetime;
	
	@Column(name = "update_datetime")
	private Date updateDatetime;
	
	@Column(name = "Deleted")
	private int deleted;
	
	@Column(name = "update_count")
	private int updateCount;
	
	@Column(name = "update_user")
	private int updateUser;
	
	@Column(name = "not_before_pay_date")
	private Date notBeforePayDate;

	public Long getClientFeeId() {
		return clientFeeId;
	}

	public void setClientFeeId(Long clientFeeId) {
		if(clientFeeId == null){
			this.clientFeeId = 0L;
		}else{
			this.clientFeeId = clientFeeId;
		}
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public String getCostCode() {
		return costCode;
	}

	public void setCostCode(String costCode) {
		this.costCode = costCode;
	}

	public Long getFeeTypeId() {
		return feeTypeId;
	}

	public void setFeeTypeId(Long feeTypeId) {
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

	public BigDecimal getCapPersonDayInvoiceAmt() {
		return capPersonDayInvoiceAmt;
	}

	public void setCapPersonDayInvoiceAmt(BigDecimal capPersonDayInvoiceAmt) {
		this.capPersonDayInvoiceAmt = capPersonDayInvoiceAmt;
	}

	public BigDecimal getMinimumPersonDayInvoiceAmount() {
		return minimumPersonDayInvoiceAmount;
	}

	public void setMinimumPersonDayInvoiceAmount(
			BigDecimal minimumPersonDayInvoiceAmount) {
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

	public void setMinimumPersonPeriodInvoiceAmount(
			BigDecimal minimumPersonPeriodInvoiceAmount) {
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

	public Date getNotBeforePayDate() {
		return notBeforePayDate;
	}

	public void setNotBeforePayDate(Date notBeforePayDate) {
		this.notBeforePayDate = notBeforePayDate;
	}
	
	/*@Column(name = "min_invoice_amt", precision = 16, scale = 2)
	private String[] defaultRate;*/
	/*
	@Column(name = "min_invoice_amt", precision = 16, scale = 2)
	private String description;*/

}
