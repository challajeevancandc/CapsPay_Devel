package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.AdjustDeductionTaxDto;

public interface AdjustDeductionsService {

    public List<AdjustBillingEmployeeComboDto> getAdjustEorEmployeeList(Long invoiceGroupId) throws Exception;
    
    public List<AdjustDeductionTaxDto> getAdjustPostTaxDeductionList(Long invoiceGroupId, Long eorEmployeeId) throws Exception;
    
    public List<AdjustDeductionTaxDto> updatePostTaxDeductions(List<AdjustDeductionTaxDto> deductionTaxDtoList) throws Exception;
}