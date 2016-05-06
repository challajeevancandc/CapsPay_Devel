package com.capspay.service.gtn;

public interface GtnPaymentService {

	void processEmployeePayments(Long invoiceGroupId, Integer updateUser) throws Exception;

}
