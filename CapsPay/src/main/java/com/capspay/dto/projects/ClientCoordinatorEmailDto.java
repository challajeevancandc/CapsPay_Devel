package com.capspay.dto.projects;

import java.io.Serializable;

public class ClientCoordinatorEmailDto implements Serializable {

	private static final long serialVersionUID = 6157484434310543402L;
	
	private String clientCoOrdinaterEmail;	
	private String clientName;
	private String projName;
	
	public String getClientCoOrdinaterEmail() {
		return clientCoOrdinaterEmail;
	}
	public void setClientCoOrdinaterEmail(String clientCoOrdinaterEmail) {
		this.clientCoOrdinaterEmail = clientCoOrdinaterEmail;
	}
	public String getClientName() {
		return clientName;
	}
	public void setClientName(String clientName) {
		this.clientName = clientName;
	}
	public String getProjName() {
		return projName;
	}
	public void setProjName(String projName) {
		this.projName = projName;
	}
	
}
