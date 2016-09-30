package com.capspay.dto.gtn;

import java.io.Serializable;

public class GtnCheckPrintingDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long invoiceGroupId;

	private Integer bankId;

	private String status;
	
	private Integer projectId;
	
	private Integer clientId;
	
	private String payDate;
	
	private Integer updateUser;
	
	private int isReprintCheck = 0;

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public Integer getBankId() {
		return bankId;
	}

	public void setBankId(Integer bankId) {
		this.bankId = bankId;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getPayDate() {
		return payDate;
	}

	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public int getIsReprintCheck() {
		return isReprintCheck;
	}

	public void setIsReprintCheck(int isReprintCheck) {
		this.isReprintCheck = isReprintCheck;
	}

}
