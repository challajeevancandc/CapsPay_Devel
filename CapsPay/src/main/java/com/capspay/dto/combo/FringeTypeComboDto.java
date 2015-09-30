package com.capspay.dto.combo;

import java.io.Serializable;
import java.math.BigInteger;

public class FringeTypeComboDto implements Serializable {

	private static final long serialVersionUID = -614856683412173654L;

	private BigInteger fringeTypeId;
	private String fringeType;
	private String fringeSubType;
	private String fringeTypes;
	


	public BigInteger getFringeTypeId() {
		return fringeTypeId;
	}

	public void setFringeTypeId(BigInteger fringeTypeId) {
		this.fringeTypeId = fringeTypeId;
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

	public String getFringeTypes() {
		return fringeTypes;
	}

	public void setFringeTypes(String fringeTypes) {
		this.fringeTypes = fringeTypes;
	}

}
