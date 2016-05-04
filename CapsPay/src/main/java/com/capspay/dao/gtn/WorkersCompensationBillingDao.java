package com.capspay.dao.gtn;

import java.util.List;

import com.capspay.dto.gtn.GtnBillingFeeDto;
import com.capspay.model.eor.BillingWorkersComp;
import com.capspay.model.eor.EorTax;

public interface WorkersCompensationBillingDao {
	List<GtnBillingFeeDto> getBillingWorkersCompensationYTDList(Long invoiceGroupId, Integer eorEmployeeId, Integer eorId, Integer payYear, String payDate);
	Boolean saveBillingWorkersCompensation(BillingWorkersComp billingWorkersComp);
	Boolean saveEorTax(EorTax eorTax);
}
