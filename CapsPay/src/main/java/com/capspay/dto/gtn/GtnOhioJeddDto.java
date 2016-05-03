package com.capspay.dto.gtn;

import java.io.Serializable;

public class GtnOhioJeddDto implements Serializable {

	private static final long serialVersionUID = -8348008951980856752L;

	private String geoCodeOhioJedd;
	private String ohioJeddId;

	public String getGeoCodeOhioJedd() {
		return geoCodeOhioJedd;
	}

	public void setGeoCodeOhioJedd(String geoCodeOhioJedd) {
		this.geoCodeOhioJedd = geoCodeOhioJedd;
	}

	public String getOhioJeddId() {
		return ohioJeddId;
	}

	public void setOhioJeddId(String ohioJeddId) {
		this.ohioJeddId = ohioJeddId;
	}

}
