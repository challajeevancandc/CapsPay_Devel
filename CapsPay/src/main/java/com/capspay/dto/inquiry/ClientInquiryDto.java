package com.capspay.dto.inquiry;

import java.io.Serializable;

public class ClientInquiryDto implements Serializable {

	private static final long serialVersionUID = -3848053211988279927L;

	private Integer clientId;
	private String clientName;

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

}
