package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

/**
 * @author svangara
 *
 */
public class InvoiceBalanceDto implements Serializable {

	private static final long serialVersionUID = -5855891465451014468L;

	private Long invoiceId;
	private BigDecimal invoiceBalance;
	private Integer isPaymentOnHold;
	private String userId;
	private Integer updateCount = 0;
	private Date updatedOn;
	private Integer updatedBy;

	public Long getInvoiceId() {
		return invoiceId;
	}

	public void setInvoiceId(Long invoiceId) {
		this.invoiceId = invoiceId;
	}

	public BigDecimal getInvoiceBalance() {
		return invoiceBalance;
	}

	public void setInvoiceBalance(BigDecimal invoiceBalance) {
		this.invoiceBalance = invoiceBalance;
	}

	public Integer getIsPaymentOnHold() {
		return isPaymentOnHold;
	}

	public void setIsPaymentOnHold(Integer isPaymentOnHold) {
		this.isPaymentOnHold = isPaymentOnHold;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdatedOn() {
		return updatedOn;
	}

	public void setUpdatedOn(Date updatedOn) {
		this.updatedOn = updatedOn;
	}

	public Integer getUpdatedBy() {
		return updatedBy;
	}

	public void setUpdatedBy(Integer updatedBy) {
		this.updatedBy = updatedBy;
	}

}
