package com.capspay.dto.combo;

import java.io.Serializable;

public class ClientHeaderComboDto implements Serializable {

	private static final long serialVersionUID = -3906755894687096063L;

	private Long clientId;
	private String clientName;
	private String clientType;
	private Integer trackingKeySetId;

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getClientType() {
		return clientType;
	}

	public void setClientType(String clientType) {
		this.clientType = clientType;
	}

	public Integer getTrackingKeySetId() {
		return trackingKeySetId;
	}

	public void setTrackingKeySetId(Integer trackingKeySetId) {
		this.trackingKeySetId = trackingKeySetId;
	}

}
