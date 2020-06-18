package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.List;

public class InvoiceGroupDeductionTaxDto implements Serializable {

	private static final long serialVersionUID = 5314100777592478772L;

	private Long invoiceGroupId;
	
	private List<AdjustDeductionTaxDto> deductionTaxDtoList;

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public List<AdjustDeductionTaxDto> getDeductionTaxDtoList() {
		return deductionTaxDtoList;
	}

	public void setDeductionTaxDtoList(List<AdjustDeductionTaxDto> deductionTaxDtoList) {
		this.deductionTaxDtoList = deductionTaxDtoList;
	}
}