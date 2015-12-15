package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.TaxPaymentDto;
import com.capspay.model.eor.TaxPayment;

public interface TaxPaymentDao {
	
	List<TaxPaymentDto> getTaxPaymentList(final Integer eorId, final String state, final Integer taxYear, final Integer taxQuarter);
	
	TaxPayment saveOrUpdateTaxPayment(TaxPayment taxPayment);
}
