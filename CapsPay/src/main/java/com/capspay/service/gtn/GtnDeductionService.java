package com.capspay.service.gtn;

import java.util.List;
import java.util.Map;

import com.capspay.dto.gtn.GtnDeductionDto;
import com.capspay.dto.setup.ContractUnionScheduleOccupationDto;

public interface GtnDeductionService {
	
	Map<Integer, List<GtnDeductionDto>> calculateGtnDeductions(Long invoiceGroupId, String payDate, Integer updateUser) throws Exception;

	void deleteTimecardDeductionsByInvoiceGroup(Long invoiceGroupId, Integer updateUser);

	List<ContractUnionScheduleOccupationDto> getPresumedSalary(Long timecardHeaderId) throws Exception;
}
