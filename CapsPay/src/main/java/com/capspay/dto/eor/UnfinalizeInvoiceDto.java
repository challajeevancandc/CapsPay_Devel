package com.capspay.dto.eor;

import java.io.Serializable;

/**
 * @author svangara
 *
 */
public class UnfinalizeInvoiceDto implements Serializable {

	private static final long serialVersionUID = 6714854634183163069L;

	private Long invoiceGroupId;
	private String userId;
	private int isExecutivePay;

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public int getIsExecutivePay() {
		return isExecutivePay;
	}

	public void setIsExecutivePay(int isExecutivePay) {
		this.isExecutivePay = isExecutivePay;
	}

}
