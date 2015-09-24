package com.capspay.dto.combo;

import java.io.Serializable;

public class DeductionClassComboDto implements Serializable {

	private static final long serialVersionUID = -1848306061019399209L;

	private Long deductionClassId;
	private Long symmetryTaxId;
	private String description;

	public Long getDeductionClassId() {
		return deductionClassId;
	}

	public void setDeductionClassId(Long deductionClassId) {
		this.deductionClassId = deductionClassId;
	}

	public Long getSymmetryTaxId() {
		return symmetryTaxId;
	}

	public void setSymmetryTaxId(Long symmetryTaxId) {
		this.symmetryTaxId = symmetryTaxId;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
