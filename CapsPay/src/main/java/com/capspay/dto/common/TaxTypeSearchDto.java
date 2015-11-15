package com.capspay.dto.common;

import java.io.Serializable;

/**
 * @author svangara
 *
 */
public class TaxTypeSearchDto implements Serializable {
	
	private static final long serialVersionUID = 1L;

	private Long taxTypeId;
	private String taxType;
	private String description;

	public Long getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Long taxTypeId) {
		this.taxTypeId = taxTypeId;
	}

	public String getTaxType() {
		return taxType;
	}

	public void setTaxType(String taxType) {
		this.taxType = taxType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
