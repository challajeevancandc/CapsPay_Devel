package com.capspay.service.gtn;

import java.util.List;
import java.util.Map;

import com.capspay.dto.gtn.GtnDeductionDto;

public interface GtnDeductionService {
	
	Map<Integer, List<GtnDeductionDto>> calculateGtnDeductions(Long invoiceGroupId, String payDate, Integer updateUser, int isPensionAdjustment);

	void deleteTimecardDeductionsByInvoiceGroup(Long invoiceGroupId, Integer updateUser);
}
