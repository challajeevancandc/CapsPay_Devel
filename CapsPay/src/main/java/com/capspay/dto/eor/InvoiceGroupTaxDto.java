package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.List;

public class InvoiceGroupTaxDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long invoiceGroupId;
	
	private List<EorTaxDto> eorTaxDtoList;

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public List<EorTaxDto> getEorTaxDtoList() {
		return eorTaxDtoList;
	}

	public void setEorTaxDtoList(List<EorTaxDto> eorTaxDtoList) {
		this.eorTaxDtoList = eorTaxDtoList;
	}
	
	

}
