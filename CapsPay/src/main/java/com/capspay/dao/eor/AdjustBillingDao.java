package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.AdjustBillingTypeComboDto;
import com.capspay.dto.eor.BillingDto;
import com.capspay.model.eor.BillingDeduction;
import com.capspay.model.eor.BillingFee;
import com.capspay.model.eor.BillingTax;
import com.capspay.model.eor.BillingWorkersComp;

public interface AdjustBillingDao {
	
	public List<BillingDto> getAdjustBillingList(Long invoiceGroupId, Integer eorEmployeeId, String billingType, Integer billingTypeId);
	
	public BillingTax saveOrUpdateBillingTax(BillingTax billingTax);
	
	public BillingDeduction saveOrUpdateBillingDeduction(BillingDeduction billingDeduction);
	
	public BillingFee saveOrUpdateBillingFee(BillingFee billingFee);
	
	public BillingWorkersComp saveOrUpdateBillingWorkersComp(BillingWorkersComp billingWorkersComp);
	
	public List<AdjustBillingEmployeeComboDto> getEorEmployeeListByInvoiceGroupId(Long invoiceGroupId);
	
	public List<AdjustBillingTypeComboDto> getBillingTypListByInvoiceGroupId(Long invoiceGroupId);
	
	public BillingDto getTimecardBillingTaxDetailsById(Long billingTaxId); 
	
	public BillingDto getTimecardDeductionDetailsById(Long billingDeductionId); 
	
	public BillingDto getTimecardFeeDetailsById(Long billingFeeId); 

	public BillingDto getTimecardFringeDetailsById(Long billingFringeId); 

	public BillingDto getTimecardWCompDetailsById(Long billingWorkersCompId); 
}
