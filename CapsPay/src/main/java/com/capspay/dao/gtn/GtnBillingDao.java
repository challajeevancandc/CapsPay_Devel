package com.capspay.dao.gtn;

import java.math.BigDecimal;
import java.util.List;

import com.capspay.dto.gtn.GtnBillingFeeDto;
import com.capspay.dto.gtn.GtnTimecardBillingDto;

public interface GtnBillingDao {

	public List<GtnTimecardBillingDto> getFeesableGrossNonFlatList(Long invoiceGroupId);
	
	public Integer getClientPayrollWeeks(Integer clientId);
	
	public List<GtnBillingFeeDto> getBillingFeesYTDList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate);
	
	public BigDecimal getClientTotalGross(Integer clientId);
	
	//public Integer getWcCodeId();
	
	public List<GtnTimecardBillingDto> getFeesableFringeList(Long invoiceGroupId);
	
}
