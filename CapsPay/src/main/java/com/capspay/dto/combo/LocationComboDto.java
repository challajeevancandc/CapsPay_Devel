package com.capspay.dto.combo;

import java.io.Serializable;

public class LocationComboDto implements Serializable {

	private static final long serialVersionUID = 1170880850713159363L;

	private Long locationId;
	private String locationCode;
	private String locationName;

	public Long getLocationId() {
		return locationId;
	}

	public void setLocationId(Long locationId) {
		this.locationId = locationId;
	}

	public String getLocationCode() {
		return locationCode;
	}

	public void setLocationCode(String locationCode) {
		this.locationCode = locationCode;
	}

	public String getLocationName() {
		return locationName;
	}

	public void setLocationName(String locationName) {
		this.locationName = locationName;
	}


}
