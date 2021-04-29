package com.capspay.dao.gtn;

import java.util.Map;

import com.capspay.model.gtn.InvoiceMessage;

public interface InvoiceMessageDao {
	
	public void saveInvoiceMessage(InvoiceMessage invoiceMessage);

	void saveInvoiceMessage(Map<String, String> params) throws Exception;

}
