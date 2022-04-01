package com.capspay.service.gtn;

import java.text.ParseException;
import java.util.List;
import java.util.Map;

import com.capspay.dto.gtn.GtnDeductionDto;
import com.capspay.dto.gtn.MtdLocalTaxLimitData;

public interface GtnEorTaxService {
	boolean processEmployees(Integer eorId,Long invoiceGroupId, String payDate, Map<Integer, 
			List<GtnDeductionDto>> deductionList, Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData, Integer updateUser, int isCalcOnHF) throws ParseException, Exception;

	boolean symmetryMockTest(Integer eorId, Long invoiceGroupId, String payDate,
			Map<Integer, List<GtnDeductionDto>> deductionList, Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData,
			Integer updateUser, int isCalcOnHF)throws ParseException, Exception;
}
