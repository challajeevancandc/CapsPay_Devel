package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.PaymentTypeDto;
import com.capspay.model.setup.PaymentType;

public interface PaymentTypeDao {

	List<PaymentTypeDto> getPaymentTypeList(Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter);

	Long getTotalPaymentType();
	
	PaymentType saveOrUpdatePaymentType(PaymentType paymentType);
}
