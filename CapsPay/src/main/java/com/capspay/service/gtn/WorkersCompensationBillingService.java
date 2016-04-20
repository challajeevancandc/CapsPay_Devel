package com.capspay.service.gtn;


public interface WorkersCompensationBillingService {

	public boolean processEmployees(Long invoiceGroupId, String payDate, Integer eorId , Integer updateUser);
}
