package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.BillingDto;

public interface AdjustBillingService {
	
	public BillingDto saveOrUpdateBilling(BillingDto billingDto) throws Exception;
	
	public List<BillingDto> getAdjustBillingList(Long invoiceGroupId, Integer eorEmployeeId) throws Exception;
	
	public List<AdjustBillingEmployeeComboDto> getEorEmployeeListByInvoiceGroupId(Long invoiceGroupId) throws Exception;

}
