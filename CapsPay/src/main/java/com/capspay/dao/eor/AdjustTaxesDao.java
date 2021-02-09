package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.EorNetRecoupDto;
import com.capspay.dto.eor.EorTaxDto;
import com.capspay.dto.eor.PaySheetDto;
import com.capspay.dto.eor.PaymentDto;
import com.capspay.model.eor.EorTax;
import com.capspay.model.gtn.Payment;

public interface AdjustTaxesDao {

    public List<AdjustBillingEmployeeComboDto> getAdjustEorEmployeeList(Long invoiceGroupId);

    public List<EorTaxDto> getAdjustEorTaxList(Long invoiceGroupId, Long eorEmployeeId);

    public PaySheetDto getPaysheetDetailsById(Long paySheetId);

    public EorNetRecoupDto getEorNetRecoupDetails(Long invoiceGroupId, Long paySheetId);

    public Integer updateEorTaxes(EorTax eorTax);
    
    public Integer updatePaySheetNet(PaySheetDto paySheetDto);
    
    public Integer updateEorEmployeeDeduction(EorNetRecoupDto eorNetRecoupDto);
    
    public Integer updateRecoupOffsettingDeduction(EorNetRecoupDto eorNetRecoupDto);
    
    public boolean insertRecoupAndOffsettingDeductions(Long invoiceGroupId, Integer updateUser, Long eorEmployeeId, String sscn, String payee, Long timecardHeaderId, Long paySheetId, String recoupAmount);
    
    public List<PaymentDto> getPaymentForPaySheet(Long paySheetId);
    
    public Integer updatePayment(Payment payment);
    
    public void updateInvoiceTotals(Long invoiceGroupId, Integer updateUser);
}
