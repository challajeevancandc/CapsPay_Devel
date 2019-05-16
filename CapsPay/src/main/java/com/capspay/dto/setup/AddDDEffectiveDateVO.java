/**
 * 
 */
package com.capspay.dto.setup;

import java.util.Date;

/**
 * @author vyella
 *
 */
public class AddDDEffectiveDateVO {
	
	private String ddEffectiveDate;
	
	private Long invoiceId;

	public String getDdEffectiveDate() {
		return ddEffectiveDate;
	}

	public void setDdEffectiveDate(String ddEffectiveDate) {
		this.ddEffectiveDate = ddEffectiveDate;
	}

	public Long getInvoiceId() {
		return invoiceId;
	}

	public void setInvoiceId(Long invoiceId) {
		this.invoiceId = invoiceId;
	}
	
}
