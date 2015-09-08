package com.capspay.dto.combo;

import java.io.Serializable;

public class LocationComboDto implements Serializable {

	private static final long serialVersionUID = 1170880850713159363L;

	private Long locationId;
	private String locCode;
	private String locName;

	public Long getLocationId() {
		return locationId;
	}

	public void setLocationId(Long locationId) {
		this.locationId = locationId;
	}

	public String getLocCode() {
		return locCode;
	}

	public void setLocCode(String locCode) {
		this.locCode = locCode;
	}

	public String getLocName() {
		return locName;
	}

	public void setLocName(String locName) {
		this.locName = locName;
	}

}
