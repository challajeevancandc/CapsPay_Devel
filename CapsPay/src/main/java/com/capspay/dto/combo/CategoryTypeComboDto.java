package com.capspay.dto.combo;

import java.io.Serializable;

public class CategoryTypeComboDto implements Serializable {

	private static final long serialVersionUID = -1086464772116187930L;

	private Integer categoryTypeId;
	private String categoryType;
	private String description;

	public Integer getCategoryTypeId() {
		return categoryTypeId;
	}

	public void setCategoryTypeId(Integer categoryTypeId) {
		this.categoryTypeId = categoryTypeId;
	}

	public String getCategoryType() {
		return categoryType;
	}

	public void setCategoryType(String categoryType) {
		this.categoryType = categoryType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
