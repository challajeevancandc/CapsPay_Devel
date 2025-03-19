package com.capspay.dto.eor;

import java.io.Serializable;

/**
 * @author svangara
 *
 */
public class UnfinalizeInvoiceDto implements Serializable {

	private static final long serialVersionUID = 6714854634183163069L;

	private Long invoiceGroupId;
	private Integer userId;
	private int isExecutivePay;
	private String batchType;

	private String invoiceGroupStatus;

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public Integer getUserId() {
		return userId;
	}

	public void setUserId(Integer userId) {
		this.userId = userId;
	}

	public int getIsExecutivePay() {
		return isExecutivePay;
	}

	public void setIsExecutivePay(int isExecutivePay) {
		this.isExecutivePay = isExecutivePay;
	}

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
	}

	public String getInvoiceGroupStatus() {
		return invoiceGroupStatus;
	}

	public void setInvoiceGroupStatus(String invoiceGroupStatus) {
		this.invoiceGroupStatus = invoiceGroupStatus;
	}
}
