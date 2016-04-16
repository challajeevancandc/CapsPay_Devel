package com.capspay.service.gtn;

public interface GtnBillingService {

	public void processFeeOnGross(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer lastYtdFeeForEmployee, Integer maximumYtdFeeForEmployee, Integer updateUser,Integer updateCount);
	
	public void processFeeOnFringes(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer lastYtdFeeForEmployee, Integer maximumYtdFeeForEmployee, Integer updateUser,Integer updateCount);
}
