package com.capspay.service.gtn;

import java.util.List;
import java.util.Map;

import com.capspay.dto.gtn.GtnDeductionDto;
import com.capspay.dto.gtn.MtdLocalTaxLimitData;

public interface GtnBillingTaxService {

	public boolean processEmployees(Integer eorId, Long invoiceGroupId, String payDate, Map<Integer, 
			List<GtnDeductionDto>> deductionList, Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData, Integer updateUser, int isCalcOnHF) throws Exception;

}
