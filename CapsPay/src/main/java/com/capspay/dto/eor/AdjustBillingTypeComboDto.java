package com.capspay.dto.eor;

import java.io.Serializable;

public class AdjustBillingTypeComboDto implements Serializable {

	private static final long serialVersionUID = -1159939933313871263L;

	private Integer billingTypeId;
	private String billingTypeDescription;
	private String billingType;

	public Integer getBillingTypeId() {
		return billingTypeId;
	}

	public void setBillingTypeId(Integer billingTypeId) {
		this.billingTypeId = billingTypeId;
	}

	public String getBillingTypeDescription() {
		return billingTypeDescription;
	}

	public void setBillingTypeDescription(String billingTypeDescription) {
		this.billingTypeDescription = billingTypeDescription;
	}

	public String getBillingType() {
		return billingType;
	}

	public void setBillingType(String billingType) {
		this.billingType = billingType;
	}

}
