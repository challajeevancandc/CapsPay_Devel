package com.capspay.dto.combo;

import java.io.Serializable;

public class CategoryTypeComboDto implements Serializable {

	private static final long serialVersionUID = -1086464772116187930L;

	private Long id;
	private String catType;
	private String description;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getCatType() {
		return catType;
	}

	public void setCatType(String catType) {
		this.catType = catType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
