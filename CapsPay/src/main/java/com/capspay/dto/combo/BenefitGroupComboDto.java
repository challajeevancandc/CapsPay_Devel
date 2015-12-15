package com.capspay.dto.combo;

import java.io.Serializable;

public class BenefitGroupComboDto implements Serializable {

	private static final long serialVersionUID = 3516873014734084633L;

	private Integer benefitGroupId;
	private String benefitGroup;
	private String description;

	public Integer getBenefitGroupId() {
		return benefitGroupId;
	}

	public void setBenefitGroupId(Integer benefitGroupId) {
		this.benefitGroupId = benefitGroupId;
	}

	public String getBenefitGroup() {
		return benefitGroup;
	}

	public void setBenefitGroup(String benefitGroup) {
		this.benefitGroup = benefitGroup;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
