package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;

public class MinorTrustFundComboDto implements Serializable {

	private static final long serialVersionUID = 2057744368161860902L;

	private Integer minorTrustFundId;
	private String state;
	private BigDecimal percentage;
	private BigDecimal minimumContractAmount;
	private Integer cutOffAge;
	private Integer isTalentOnly;
	private String glAccount;

	public Integer getMinorTrustFundId() {
		return minorTrustFundId;
	}

	public void setMinorTrustFundId(Integer minorTrustFundId) {
		this.minorTrustFundId = minorTrustFundId;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public BigDecimal getPercentage() {
		return percentage;
	}

	public void setPercentage(BigDecimal percentage) {
		this.percentage = percentage;
	}

	public BigDecimal getMinimumContractAmount() {
		return minimumContractAmount;
	}

	public void setMinimumContractAmount(BigDecimal minimumContractAmount) {
		this.minimumContractAmount = minimumContractAmount;
	}

	public Integer getCutOffAge() {
		return cutOffAge;
	}

	public void setCutOffAge(Integer cutOffAge) {
		this.cutOffAge = cutOffAge;
	}

	public Integer getIsTalentOnly() {
		return isTalentOnly;
	}

	public void setIsTalentOnly(Integer isTalentOnly) {
		this.isTalentOnly = isTalentOnly;
	}

	public String getGlAccount() {
		return glAccount;
	}

	public void setGlAccount(String glAccount) {
		this.glAccount = glAccount;
	}

}