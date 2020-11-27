/**
 * 
 */
package com.capspay.dto.setup;

/**
 * @author vyella
 *
 */
public class InvoiceDataVO {
	
	private Long invoiceGroupId;
	
	private String status;
	
	private String ddEffectiveDate;
	

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public String getDdEffectiveDate() {
		return ddEffectiveDate;
	}

	public void setDdEffectiveDate(String ddEffectiveDate) {
		this.ddEffectiveDate = ddEffectiveDate;
	}
	
}
