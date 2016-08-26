package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.AdjustBillingTypeComboDto;
import com.capspay.dto.eor.BillingDto;

public interface AdjustBillingService {
	
	public BillingDto saveOrUpdateBilling(BillingDto billingDto) throws Exception;
	
	public List<BillingDto> getAdjustBillingList(Long invoiceGroupId, Integer eorEmployeeId, String billingType, Integer billingTypeId) throws Exception;
	
	public List<AdjustBillingEmployeeComboDto> getEorEmployeeListByInvoiceGroupId(Long invoiceGroupId) throws Exception;
	
	public List<AdjustBillingTypeComboDto> getBillingTypListByInvoiceGroupId(Long invoiceGroupId) throws Exception;

}
