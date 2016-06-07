package com.capspay.service.gtn;


public interface GtnBillingService {

	public boolean processFeeOnGross(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser) throws Exception;
	
	public boolean processFeeOnFringes(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser) throws Exception;
	
	public boolean processFeeOnTaxes(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser) throws Exception;
	
	public boolean processBatchLevelFee(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser) throws Exception;
	
	public boolean processFeesOnWComp(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser) throws Exception;
	
	public Integer deleteBillingfee(Long invoiceGroupId) throws Exception; // SP
	
//	public Integer deleteBatchLevelfee(Long invoiceGroupId) throws Exception; //SP
	
	public Integer deleteBillingFeesForFringes(Long invoiceGroupId) throws Exception;
	
	public Integer deleteBillingFeesForTaxes(Long invoiceGroupId) throws Exception;
	
	public Integer deleteBillingFeesForWcomp(Long invoiceGroupId) throws Exception;
	
	public Integer deleteFeesTaxesByInvg(Long invoiceGroupId, Integer updateUser) throws Exception;
}


