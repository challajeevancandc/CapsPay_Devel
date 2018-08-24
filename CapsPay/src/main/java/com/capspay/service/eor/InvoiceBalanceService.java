package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.combo.ClientProjectCreditTermDto;
import com.capspay.dto.eor.InvoiceBalanceDto;

public interface InvoiceBalanceService {

	List<InvoiceBalanceDto> getInvoiceBalance(Integer invoiceNumber) throws Exception;
	
	List<ClientProjectCreditTermDto> getClientOrProjectCreditTermComboList(Integer invoiceNumber) throws Exception;
	
	InvoiceBalanceDto updateInvoiceBalance(InvoiceBalanceDto invoiceBalanceDto) throws Exception;
}
