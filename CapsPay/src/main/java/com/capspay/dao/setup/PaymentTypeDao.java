package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.PaymentTypeDto;
import com.capspay.model.setup.PaymentType;
import com.capspay.utils.IntString;

import java.util.Map;

public interface PaymentTypeDao {

	List<PaymentTypeDto> getPaymentTypeList(Integer page, Integer startIndex, Integer pageSize, String sortParams, String filterParams);

	Integer getTotalPaymentType(String filterParams);

	PaymentType saveOrUpdatePaymentType(PaymentType paymentType);

	Integer isPaymentTypeInUse(Integer payTypeId);


	List<Map<String,Object>> getPaymentTypes(String paymentType,String description) throws Exception;

    List<Map<String, Object>> getPaymentTypesList(String searchstring);

	List<IntString> getDeductionTypeList();

}
