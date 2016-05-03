package com.capspay.dao.gtn;

import java.math.BigDecimal;
import java.util.List;

import com.capspay.dto.gtn.GtnBillingFeeDto;
import com.capspay.dto.gtn.GtnTimecardBillingDto;
import com.capspay.model.gtn.BatchBillingFee;

public interface GtnBillingDao {

	public List<GtnTimecardBillingDto> getFeesableGrossNonFlatList(Long invoiceGroupId);
	
	public Integer getClientPayrollWeeks(Integer clientId);
	
	public List<GtnBillingFeeDto> getBillingFeesYTDList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate);
	
	public BigDecimal getClientTotalGross(Integer clientId);
	
	//public Integer getWcCodeId();
	
	public List<GtnTimecardBillingDto> getFeesableFringeList(Long invoiceGroupId);
	
	public List<GtnTimecardBillingDto> getFeesableTaxList(Long invoiceGroupId);
	
	public List<GtnTimecardBillingDto> getBatchLevelFeeList(Long invoiceGroupId);
	
	public List<GtnTimecardBillingDto> getFeesableWCompList(Long invoiceGroupId);
	
	public BatchBillingFee saveOrUpdateBatchLevelBillingFee(BatchBillingFee batchBilling);
	
	public Integer deleteBillingfee(Long invoiceGroupId); // SP
	
//	public Integer deleteBatchLevelfee(Long invoiceGroupId); //SP
	
	public Integer deleteBillingFeesForFringes(Long invoiceGroupId);
	
	public Integer deleteBillingFeesForTaxes(Long invoiceGroupId);
	
	public Integer deleteBillingFeesForWcomp(Long invoiceGroupId);
	
	public Integer deleteFeesTaxesByInvg(Long invoiceGroupId, Integer updateUser) throws Exception;
	
}
