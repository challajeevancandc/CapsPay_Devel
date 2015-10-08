package com.capspay.dto.combo;

import java.io.Serializable;

public class DeductionTypeComboDto implements Serializable {

	private static final long serialVersionUID = 7047424525215603891L;

	private Long deductionTypeId;
	private String deductionType;
	private String description;
	private Integer isBillableDeduction;

	public Long getDeductionTypeId() {
		return deductionTypeId;
	}

	public void setDeductionTypeId(Long deductionTypeId) {
		this.deductionTypeId = deductionTypeId;
	}

	public String getDeductionType() {
		return deductionType;
	}

	public void setDeductionType(String deductionType) {
		this.deductionType = deductionType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getIsBillableDeduction() {
		return isBillableDeduction;
	}

	public void setIsBillableDeduction(Integer isBillableDeduction) {
		this.isBillableDeduction = isBillableDeduction;
	}

}
