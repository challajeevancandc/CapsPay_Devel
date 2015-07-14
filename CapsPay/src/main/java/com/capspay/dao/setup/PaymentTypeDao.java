package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.PaymentType;

public interface PaymentTypeDao {

	List<PaymentType> getPaymentTypeList(Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter);

	// List<PaymentType> getPaymentTypeList();
	Long getTotalPaymentType(String filter);

	PaymentType saveOrUpdatePaymentType(PaymentType paymentType);
}
