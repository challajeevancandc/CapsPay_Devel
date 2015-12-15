package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.TaxPaymentDto;

public interface TaxPaymentService {

	List<TaxPaymentDto> getTaxPaymentList(final Integer eorId, final String state, final Integer taxYear, final Integer taxQuarter) throws Exception;
	
	TaxPaymentDto saveOrUpdateTaxPayment(TaxPaymentDto taxPaymentDto) throws Exception;
}
