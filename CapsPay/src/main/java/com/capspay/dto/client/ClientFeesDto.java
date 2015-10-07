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
	private BigDecimal minimumPersonDayInvoiceAmount;
	private BigDecimal capPersonPeriodInvoiceAmount;
	private BigDecimal minimumPersonPeriodInvoiceAmount;
	private BigDecimal capPersonYTDAmount;
	private BigDecimal capPersonInvoiceAmount;
	private BigDecimal capTotalInvoiceAmount;
	private BigDecimal rate;
	private int isDefault;
	private Date createDatetime;
	private Date updateDatetime;
	private int deleted = 0;
	private int updateCount = 0;
	private Date notBeforePayDate;
	private int updateUser;	//user Id
	private String userId;	//user Name Login name
	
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
	public String getUserId() {
		return userId;
	}
	public void setUserId(String userId) {
		this.userId = userId;
	}
}
