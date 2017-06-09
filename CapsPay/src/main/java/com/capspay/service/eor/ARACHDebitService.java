package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.ARACHDebitsDto;

public interface ARACHDebitService {

    public List<ARACHDebitsDto> getARACHDebitInvoiceList(Integer clientId, Integer projectId, String invoiceGroupFrom,
			String invoiceGroupTo, String invoiceNumberFrom, String invoiceNumberTo, String invoiceDateFrom,
			String invoiceDateTo, String paymentDueDateFrom, String paymentDueDateTo, String creditTerms,
			Integer isPaymentOnHold, Integer isACHDebitSpecialRequirements, Integer eorId, Long userId) throws Exception;

}
