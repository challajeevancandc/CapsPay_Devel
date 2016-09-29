package com.capspay.dto.setup;

import java.io.Serializable;

public class wcGroupDetail implements Serializable {

	private static final long serialVersionUID = 4511027293793289385L;

	private Integer wcGroupDetailId;
	private Integer wcCodeId;
	private String subWorkersCompCode;
	
	public Integer getWcGroupDetailId() {
		return wcGroupDetailId;
	}

	public void setWcGroupDetailId(Integer wcGroupDetailId) {
		this.wcGroupDetailId = wcGroupDetailId;
	}

	public Integer getWcCodeId() {
		return wcCodeId;
	}

	public void setWcCodeId(Integer wcCodeId) {
		this.wcCodeId = wcCodeId;
	}

	public String getSubWorkersCompCode() {
		return subWorkersCompCode;
	}

	public void setSubWorkersCompCode(String subWorkersCompCode) {
		this.subWorkersCompCode = subWorkersCompCode;
	}

}
