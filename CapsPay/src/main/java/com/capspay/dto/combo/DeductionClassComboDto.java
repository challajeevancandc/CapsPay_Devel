package com.capspay.dto.combo;

import java.io.Serializable;
import java.util.Date;

public class DeductionClassComboDto implements Serializable {

	private static final long serialVersionUID = -1848306061019399209L;

	private Long id;
	private Integer symmetryTaxId;
	private String description;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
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
