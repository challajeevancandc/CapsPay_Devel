package com.capspay.service.gtn;

import com.capspay.dto.eor.PreInvoiceAuditDto;

public interface GtnPaymentService {

	boolean processEmployeePayments(Long invoiceGroupId, Integer updateUser, int isFinalized, PreInvoiceAuditDto invGrpDetails) throws Exception;

	boolean processReissuePayments(Long invoiceGroupId, Integer updateUser, int isFinalized) throws Exception;

}
