package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.EorTaxDto;

public interface AdjustTaxesService {

    public List<AdjustBillingEmployeeComboDto> getAdjustEorEmployeeList(Long invoiceGroupId) throws Exception;
    
    public List<EorTaxDto> getAdjustEorTaxList(Long invoiceGroupId, Long eorEmployeeId) throws Exception;

    public List<EorTaxDto> updateEorTaxes(List<EorTaxDto> eorTaxDtoList) throws Exception;
    
    public void updateInvoiceTotals(Long invoiceGroupId, Integer updateUser) throws Exception;

}
