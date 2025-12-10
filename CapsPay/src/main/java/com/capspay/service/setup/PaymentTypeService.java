package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.PaymentTypeDto;
import com.capspay.utils.IntString;

import java.util.Map;

public interface PaymentTypeService {

	List<PaymentTypeDto> getPaymentTypeList(Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) throws Exception;

	Integer getTotalPaymentType(String filterParam) throws Exception;

	PaymentTypeDto saveOrUpdatePaymentType(PaymentTypeDto paymentTypeDto) throws Exception;


	List<Map<String,Object>> getPaymentTypes(String paymentType,String description) throws Exception;

	List<Map<String, Object>> getPaymentTypesList(String searchstring) throws Exception;

	List<IntString> getDeductionTypeList() throws Exception;
}
