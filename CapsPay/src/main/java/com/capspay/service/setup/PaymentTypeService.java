package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.PaymentTypeDto;

public interface PaymentTypeService {

	List<PaymentTypeDto> getPaymentTypeList(Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter);

	// List<PaymentTypeDto> getPaymentTypeList();

	Long getTotalPaymentType(String filter);

	PaymentTypeDto saveOrUpdatePaymentType(PaymentTypeDto paymentTypeDto);
}
