package com.capspay.dto.combo;

import java.io.Serializable;

public class DeductionClassComboDto implements Serializable {

	private static final long serialVersionUID = -1848306061019399209L;

	private Integer deductionClassId;
	private Integer symmetryTaxId;
	private String description;

	public Integer getDeductionClassId() {
		return deductionClassId;
	}

	public void setDeductionClassId(Integer deductionClassId) {
		this.deductionClassId = deductionClassId;
	}

	public Integer getSymmetryTaxId() {
		return symmetryTaxId;
	}

	public void setSymmetryTaxId(Integer symmetryTaxId) {
		this.symmetryTaxId = symmetryTaxId;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
