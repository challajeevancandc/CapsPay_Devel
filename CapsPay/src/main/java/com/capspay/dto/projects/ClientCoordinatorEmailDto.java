package com.capspay.dto.projects;

import java.io.Serializable;

public class ClientCoordinatorEmailDto implements Serializable {

	private static final long serialVersionUID = 6157484434310543402L;
	
	private String clientCoOrdinaterEmail;	
	
	public String getClientCoOrdinaterEmail() {
		return clientCoOrdinaterEmail;
	}
	public void setClientCoOrdinaterEmail(String clientCoOrdinaterEmail) {
		this.clientCoOrdinaterEmail = clientCoOrdinaterEmail;
	}
	
}
