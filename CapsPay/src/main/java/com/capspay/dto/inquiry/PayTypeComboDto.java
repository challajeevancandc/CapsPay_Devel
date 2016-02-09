package com.capspay.dto.inquiry;

import java.io.Serializable;

public class PayTypeComboDto implements Serializable {

	private static final long serialVersionUID = -5410491726374738981L;

	private Integer payTypeId;
	private String payType;
	private String description;

	public Integer getPayTypeId() {
		return payTypeId;
	}

	public void setPayTypeId(Integer payTypeId) {
		this.payTypeId = payTypeId;
	}

	public String getPayType() {
		return payType;
	}

	public void setPayType(String payType) {
		this.payType = payType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
