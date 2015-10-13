package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.PaymentTypeDto;

public interface PaymentTypeService {

	List<PaymentTypeDto> getPaymentTypeList(Integer page, Integer startIndex,Integer pageSize, String sortColumn, String sortDirection,String filter) throws Exception;

	Long getTotalPaymentType(String filter) throws Exception;

	PaymentTypeDto saveOrUpdatePaymentType(PaymentTypeDto paymentTypeDto) throws Exception;
}
