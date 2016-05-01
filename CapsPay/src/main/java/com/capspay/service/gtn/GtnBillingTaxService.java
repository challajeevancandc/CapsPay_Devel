package com.capspay.service.gtn;

public interface GtnBillingTaxService {

	public void processEmployees(Integer eorId, Long invoiceGroupId, String payDate, Integer updateUser) throws Exception;

}
