package com.capspay.dto.client;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ClientFeesDto implements Serializable {

	/**
	 * 
	 */
	private static final long serialVersionUID = -982964397055767872L;
	
	private Long clientFeeId;
	private Long clientId;
	private String costCode;
	private Long feeTypeId;
	private BigDecimal minimumInvoiceAmount;	
	private BigDecimal minimumPersonInvoiceAmount;
	private int notBeforeClientPayrollWeeks;
	private BigDecimal notBeforeClientTotalGross;
	private BigDecimal capPersonDayInvoiceAmt;
	private BigDecimal minPersonDayInvoiceAmt;
	private BigDecimal capPersonPeriodInvoiceAmt;
	private BigDecimal minPersonPeriodInvoiceAmt;
	private BigDecimal capPersonYTDAmt;
	private BigDecimal capPersonInvoiceAmount;
	private BigDecimal capTotalInvoiceAmount;
	private BigDecimal rate;
	private int isDefault;
	private Date createDatetime;
	private Date updateDatetime;
	private int deleted = 0;
	private int updateCount = 0;
	private int updateUser;
	private Date notBeforePayDate;
	
	public Long getClientFeeId() {
		return clientFeeId;
	}
	public void setClientFeeId(Long clientFeeId) {
		this.clientFeeId = clientFeeId;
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
	public BigDecimal getMinPersonDayInvoiceAmt() {
		return minPersonDayInvoiceAmt;
	}
	public void setMinPersonDayInvoiceAmt(BigDecimal minPersonDayInvoiceAmt) {
		this.minPersonDayInvoiceAmt = minPersonDayInvoiceAmt;
	}
	public BigDecimal getCapPersonPeriodInvoiceAmt() {
		return capPersonPeriodInvoiceAmt;
	}
	public void setCapPersonPeriodInvoiceAmt(BigDecimal capPersonPeriodInvoiceAmt) {
		this.capPersonPeriodInvoiceAmt = capPersonPeriodInvoiceAmt;
	}
	public BigDecimal getMinPersonPeriodInvoiceAmt() {
		return minPersonPeriodInvoiceAmt;
	}
	public void setMinPersonPeriodInvoiceAmt(BigDecimal minPersonPeriodInvoiceAmt) {
		this.minPersonPeriodInvoiceAmt = minPersonPeriodInvoiceAmt;
	}
	public BigDecimal getCapPersonYTDAmt() {
		return capPersonYTDAmt;
	}
	public void setCapPersonYTDAmt(BigDecimal capPersonYTDAmt) {
		this.capPersonYTDAmt = capPersonYTDAmt;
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
	

}
