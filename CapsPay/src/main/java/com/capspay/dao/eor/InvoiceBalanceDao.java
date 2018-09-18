package com.capspay.dao.eor;

import java.math.BigDecimal;
import java.util.List;

import com.capspay.dto.combo.ClientProjectCreditTermDto;
import com.capspay.dto.eor.InvoiceBalanceDto;
import com.capspay.model.gtn.Invoice;

public interface InvoiceBalanceDao {
	
	List<InvoiceBalanceDto> getInvoiceBalance(Integer invoiceNumber);
	
	List<ClientProjectCreditTermDto> getClientOrProjectCreditTermComboList(Integer invoiceNumber);
	
	Invoice updateInvoiceBalance(Invoice invoice);
	
	void addPaymentRecord(Long invoiceId, BigDecimal paymentRecordAmount, String paymentRecordNotes, Integer updatedBy);
}