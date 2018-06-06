package com.capspay.dto.combo;

import java.io.Serializable;

public class TitleComboDto implements Serializable {

	private static final long serialVersionUID = -3333404914971782742L;

	private Integer titleId;
	private String titleName;

	public Integer getTitleId() {
		return titleId;
	}

	public void setTitleId(Integer titleId) {
		this.titleId = titleId;
	}

	public String getTitleName() {
		return titleName;
	}

	public void setTitleName(String titleName) {
		this.titleName = titleName;
	}

}