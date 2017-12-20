package com.capspay.dto.combo;

import java.io.Serializable;

public class HeadTaxComboDto implements Serializable {

	private static final long serialVersionUID = 6297402937450548521L;

	private Integer nonSymmetryTaxId;
	private Integer taxTypeId;
	private String taxTypeDescription;

	public Integer getNonSymmetryTaxId() {
		return nonSymmetryTaxId;
	}

	public void setNonSymmetryTaxId(Integer nonSymmetryTaxId) {
		this.nonSymmetryTaxId = nonSymmetryTaxId;
	}

	public Integer getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Integer taxTypeId) {
		this.taxTypeId = taxTypeId;
	}

	public String getTaxTypeDescription() {
		return taxTypeDescription;
	}

	public void setTaxTypeDescription(String taxTypeDescription) {
		this.taxTypeDescription = taxTypeDescription;
	}
}
