package com.capspay.service.gtn;

import java.text.ParseException;
import java.util.List;
import java.util.Map;

import com.capspay.dto.gtn.GtnDeductionDto;

public interface GtnEorTaxService {
	boolean processEmployees(Integer eorId,Long invoiceGroupId, String payDate, Map<Integer, List<GtnDeductionDto>> deductionList, Integer updateUser) throws ParseException, Exception;
}
