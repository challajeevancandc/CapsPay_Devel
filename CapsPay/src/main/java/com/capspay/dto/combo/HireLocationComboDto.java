package com.capspay.dto.combo;

import java.io.Serializable;

public class HireLocationComboDto implements Serializable {

	private static final long serialVersionUID = 2209088340104516120L;

	private Long hireLocationId;
	private String hireLocationCode;
	private String hireLocationName;

	

	public Long getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Long hireLocationId) {
		this.hireLocationId = hireLocationId;
	}

	public String getHireLocationCode() {
		return hireLocationCode;
	}

	public void setHireLocationCode(String hireLocationCode) {
		this.hireLocationCode = hireLocationCode;
	}

	public String getHireLocationName() {
		return hireLocationName;
	}

	public void setHireLocationName(String hireLocationName) {
		this.hireLocationName = hireLocationName;
	}

}
