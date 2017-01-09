package com.capspay.service.gtn;

public interface GtnPaymentService {

	boolean processEmployeePayments(Long invoiceGroupId, Integer updateUser, int isFinalized) throws Exception;

	boolean processReissuePayments(Long invoiceGroupId, Integer updateUser, int isFinalized) throws Exception;

}
