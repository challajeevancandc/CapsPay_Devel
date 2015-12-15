package com.capspay.dto.client;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ClientOtPremiumMultiplierDto implements Serializable {

	private static final long serialVersionUID = 3808996284092248442L;
	
	private Integer clientOtPremiumMultiplierId;
	private Integer clientId;
	private Integer otPremiumBasedOn;
	private Integer htgMultiplier;
	private Integer otPremiumMultiplier;
	private BigDecimal otPremiumMultiplierDecimal;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	

	public Integer getClientOtPremiumMultiplierId() {
		return clientOtPremiumMultiplierId;
	}

	public void setClientOtPremiumMultiplierId(Integer clientOtPremiumMultiplierId) {
		this.clientOtPremiumMultiplierId = clientOtPremiumMultiplierId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getOtPremiumBasedOn() {
		return otPremiumBasedOn;
	}

	public void setOtPremiumBasedOn(Integer otPremiumBasedOn) {
		this.otPremiumBasedOn = otPremiumBasedOn;
	}

	public Integer getHtgMultiplier() {
		return htgMultiplier;
	}

	public void setHtgMultiplier(Integer htgMultiplier) {
		this.htgMultiplier = htgMultiplier;
	}

	public Integer getOtPremiumMultiplier() {
		return otPremiumMultiplier;
	}

	public void setOtPremiumMultiplier(Integer otPremiumMultiplier) {
		this.otPremiumMultiplier = otPremiumMultiplier;
	}

	public BigDecimal getOtPremiumMultiplierDecimal() {
		return otPremiumMultiplierDecimal;
	}

	public void setOtPremiumMultiplierDecimal(BigDecimal otPremiumMultiplierDecimal) {
		this.otPremiumMultiplierDecimal = otPremiumMultiplierDecimal;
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

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

}
