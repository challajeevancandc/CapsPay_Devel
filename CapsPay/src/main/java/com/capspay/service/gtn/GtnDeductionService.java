package com.capspay.service.gtn;



public interface GtnDeductionService {
	void calculateGtnDeductions(Long invoiceGroupId, String payDate);

	void deleteTimecardDeductionsByInvoiceGroup(Long invoiceGroupId, Integer updateUser);
}
