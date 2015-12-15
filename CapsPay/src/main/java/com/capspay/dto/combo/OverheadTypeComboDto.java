package com.capspay.dto.combo;

import java.io.Serializable;

public class OverheadTypeComboDto implements Serializable {

	private static final long serialVersionUID = -5860510440353080297L;

	private Integer overheadTypeId;
	private String overheadType;
	private String description;


	public Integer getOverheadTypeId() {
		return overheadTypeId;
	}

	public void setOverheadTypeId(Integer overheadTypeId) {
		this.overheadTypeId = overheadTypeId;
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
