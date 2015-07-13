package com.capspay.dto.combo;

import java.io.Serializable;

public class HireLocationComboDto implements Serializable {

	private static final long serialVersionUID = 2209088340104516120L;

	private Long id;
	private String hireLocationCode;
	private String hireLocationName;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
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
