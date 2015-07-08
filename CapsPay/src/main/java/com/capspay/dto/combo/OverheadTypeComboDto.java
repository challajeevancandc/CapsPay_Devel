package com.capspay.dto.combo;

import java.io.Serializable;

public class OverheadTypeComboDto implements Serializable {

	private static final long serialVersionUID = -5860510440353080297L;

	private Long id;
	private String overheadType;
	private String description;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getOverheadType() {
		return overheadType;
	}

	public void setOverheadType(String overheadType) {
		this.overheadType = overheadType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
