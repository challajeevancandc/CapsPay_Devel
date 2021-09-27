package com.capspay.dto.projects;

import java.io.Serializable;

public class ClientCoordinatorEmailDto implements Serializable {

	private static final long serialVersionUID = 6157484434310543402L;
	
	private String clientCoOrdinaterEmail;
	private String clientName;
	private String projName;
	private Integer clientCount;
	private Integer projCount;
	private Integer batchId;
	private double invoiceTotalAmount;
	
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
	public Integer getClientCount() {
		return clientCount;
	}
	public void setClientCount(Integer clientCount) {
		this.clientCount = clientCount;
	}
	public Integer getProjCount() {
		return projCount;
	}
	public void setProjCount(Integer projCount) {
		this.projCount = projCount;
	}
	public Integer getBatchId() {
		return batchId;
	}
	public void setBatchId(Integer batchId) {
		this.batchId = batchId;
	}
	public double getInvoiceTotalAmount() {
		return invoiceTotalAmount;
	}
	public void setInvoiceTotalAmount(double invoiceTotalAmount) {
		this.invoiceTotalAmount = invoiceTotalAmount;
	}
	
}
