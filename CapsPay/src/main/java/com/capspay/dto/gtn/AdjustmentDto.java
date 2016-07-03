package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class AdjustmentDto implements Serializable {
	
	/**
	 * 
	 */
	private static final long serialVersionUID = 2269821570744625161L;

	private Long timecardHeaderId;
	
	private Integer eorEmployeeId;
	
	private Integer eorId;
	
	private Integer rowId;
	
	private String rowType;
	
	private String rowTableType;
	
	private BigDecimal ytdLimit;
	
	private BigDecimal taxable;
	
	private BigDecimal calculatedOn;
	
	private BigDecimal amount;
	
	private BigDecimal taxRate;
	
	private int isSupplementalPay;

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public Integer getRowId() {
		return rowId;
	}

	public void setRowId(Integer rowId) {
		this.rowId = rowId;
	}

	public String getRowType() {
		return rowType;
	}

	public void setRowType(String rowType) {
		this.rowType = rowType;
	}

	public String getRowTableType() {
		return rowTableType;
	}

	public void setRowTableType(String rowTableType) {
		this.rowTableType = rowTableType;
	}

	public BigDecimal getYtdLimit() {
		return ytdLimit;
	}

	public void setYtdLimit(BigDecimal ytdLimit) {
		this.ytdLimit = ytdLimit;
	}

	public BigDecimal getTaxable() {
		return taxable;
	}

	public void setTaxable(BigDecimal taxable) {
		this.taxable = taxable;
	}

	public BigDecimal getCalculatedOn() {
		return calculatedOn;
	}

	public void setCalculatedOn(BigDecimal calculatedOn) {
		this.calculatedOn = calculatedOn;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

	public BigDecimal getTaxRate() {
		return taxRate;
	}

	public void setTaxRate(BigDecimal taxRate) {
		this.taxRate = taxRate;
	}

	public int getIsSupplementalPay() {
		return isSupplementalPay;
	}

	public void setIsSupplementalPay(int isSupplementalPay) {
		this.isSupplementalPay = isSupplementalPay;
	}
	
	
	
}
