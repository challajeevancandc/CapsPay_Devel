package com.capspay.dao.eor;

import java.math.BigDecimal;
import java.util.List;

import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.AdjustDeductionTaxDto;
import com.capspay.model.batch.TimecardDeduction;

public interface AdjustDeductionsDao {

    public List<AdjustBillingEmployeeComboDto> getAdjustEorEmployeeList(Long invoiceGroupId);
    
    public List<AdjustDeductionTaxDto> getAdjustPostTaxDeductionList(Long invoiceGroupId, Long eorEmployeeId);
    
    public TimecardDeduction updatePostTaxDeductions(TimecardDeduction timecardDeduction);
    
    public void updatePostTaxAdjustBillingDeductions(Integer deductionTypeId, Long timecardHeaderId, BigDecimal amount, Integer updatedUser);
}
