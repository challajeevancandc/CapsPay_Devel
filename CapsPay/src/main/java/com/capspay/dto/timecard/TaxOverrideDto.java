package com.capspay.dto.timecard;

import java.io.Serializable;

public class TaxOverrideDto implements Serializable{
	
	private Integer tcTaxOverrideId;
	private Long timecardHeaderId;
	private Integer  taxTypeId;
	private String description;
	private Long taxOverrideAmount;
	private Integer updateUser; 
	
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
	public Long getTaxOverrideAmount() {
		return taxOverrideAmount;
	}
	public void setTaxOverrideAmount(Long taxOverrideAmount) {
		this.taxOverrideAmount = taxOverrideAmount;
	}
	public Integer getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	
	
}