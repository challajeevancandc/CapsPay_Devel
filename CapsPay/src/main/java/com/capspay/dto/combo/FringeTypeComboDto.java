package com.capspay.dto.combo;

import java.io.Serializable;

public class FringeTypeComboDto implements Serializable {

	private static final long serialVersionUID = -614856683412173654L;

	private Long id;
	private String fringeType;
	private String fringeSubType;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getFringeType() {
		return fringeType;
	}

	public void setFringeType(String fringeType) {
		this.fringeType = fringeType;
	}

	public String getFringeSubType() {
		return fringeSubType;
	}

	public void setFringeSubType(String fringeSubType) {
		this.fringeSubType = fringeSubType;
	}

}
