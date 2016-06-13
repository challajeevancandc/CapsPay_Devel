package com.capspay.service.gtn;

public interface GtnPaymentService {

	boolean processEmployeePayments(Long invoiceGroupId, Integer updateUser) throws Exception;

}
