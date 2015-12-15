package com.capspay.dto.combo;

import java.io.Serializable;

public class WcGroupComboDto implements Serializable {

	private static final long serialVersionUID = 8375658228154195479L;

	private Integer wcGroupId;
	private String wcGroup;
	private String description;
	private Integer isExcludeCorp;

	public Integer getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Integer wcGroupId) {
		this.wcGroupId = wcGroupId;
	}

	public String getWcGroup() {
		return wcGroup;
	}

	public void setWcGroup(String wcGroup) {
		this.wcGroup = wcGroup;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getIsExcludeCorp() {
		return isExcludeCorp;
	}

	public void setIsExcludeCorp(Integer isExcludeCorp) {
		this.isExcludeCorp = isExcludeCorp;
	}

}
