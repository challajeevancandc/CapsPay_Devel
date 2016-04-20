package com.capspay.service.gtn;



public interface GtnDeductionService {
	
	public void calculateGtnDeductions(Long invoiceGroupId, String payDate);

}
