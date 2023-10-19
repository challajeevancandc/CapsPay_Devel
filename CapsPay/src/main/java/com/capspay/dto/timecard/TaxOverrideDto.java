package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class TaxOverrideDto implements Serializable{
	
	private Integer tcTaxOverrideId;
	private Long timecardHeaderId;
	private Integer  taxTypeId;
	private String description;
	private BigDecimal taxOverrideAmount = BigDecimal.ZERO;
	private Integer updateUser; 
	private BigDecimal taxWithHeld;
	private BigDecimal netAmount;
	private BigDecimal taxCalculatedOn;
	
	
	public Integer getTcTaxOverrideId() {
		return tcTaxOverrideId;
	}
	public void setTcTaxOverrideId(Integer tcTaxOverrideId) {
		this.tcTaxOverrideId = tcTaxOverrideId;
	}
	
	public Integer getTaxTypeId() {
		return taxTypeId;
	}
	public void setTaxTypeId(Integer taxTypeId) {
		this.taxTypeId = taxTypeId;
	}
	public String getDescription() {
		return description;
	}
	public void setDescription(String description) {
		this.description = description;
	}
	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}
	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}
	public BigDecimal getTaxOverrideAmount() {
		return taxOverrideAmount;
	}
	public void setTaxOverrideAmount(BigDecimal taxOverrideAmount) {
		this.taxOverrideAmount = taxOverrideAmount;
	}
	public Integer getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	public BigDecimal getTaxWithHeld() {
		return taxWithHeld;
	}
	public void setTaxWithHeld(BigDecimal taxWithHeld) {
		this.taxWithHeld = taxWithHeld;
	}
	public BigDecimal getNetAmount() {
		return netAmount;
	}
	public void setNetAmount(BigDecimal netAmount) {
		this.netAmount = netAmount;
	}
	public BigDecimal getTaxCalculatedOn() {
		return taxCalculatedOn;
	}
	public void setTaxCalculatedOn(BigDecimal taxCalculatedOn) {
		this.taxCalculatedOn = taxCalculatedOn;
	}
	
	
}