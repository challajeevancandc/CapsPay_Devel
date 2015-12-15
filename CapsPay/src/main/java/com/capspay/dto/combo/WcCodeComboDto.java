package com.capspay.dto.combo;

import java.io.Serializable;

public class WcCodeComboDto implements Serializable {

	private static final long serialVersionUID = 4777671670258996237L;

	private Integer wcCodeId;
	private String wcCode;
	private String description;

	

	public Integer getWcCodeId() {
		return wcCodeId;
	}

	public void setWcCodeId(Integer wcCodeId) {
		this.wcCodeId = wcCodeId;
	}

	public String getWcCode() {
		return wcCode;
	}

	public void setWcCode(String wcCode) {
		this.wcCode = wcCode;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

}
