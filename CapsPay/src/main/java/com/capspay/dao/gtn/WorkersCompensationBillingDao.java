package com.capspay.dao.gtn;

import java.util.List;

import com.capspay.dto.gtn.CompableGrossDto;
import com.capspay.dto.gtn.WorkCompensationDto;
import com.capspay.model.eor.BillingWorkersComp;
import com.capspay.model.eor.EorTax;

public interface WorkersCompensationBillingDao {

public List<CompableGrossDto> getCompableGrossList(Long invoiceGroupId);
public List<WorkCompensationDto> getBillingWorkersCompensationYTDList(Long invoiceGroupId, Integer eorEmployeeId, Integer eorId, Integer payYear, String payDate);
public Boolean saveBillingWorkersCompensation(BillingWorkersComp billingWorkersComp);
public Boolean saveEorTax(EorTax eorTax);
}
