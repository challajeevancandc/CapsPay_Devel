package com.capspay.service.setup;

import java.util.List;
import java.util.Map;

import com.capspay.dto.setup.ContractUnionScheduleOccupationScaleDto;
import com.capspay.dto.setup.UnionOccupationDetailsComboDto;

public interface ContractUnionScheduleOccupationScaleService {

	List<ContractUnionScheduleOccupationScaleDto> getContractUnionScheduleOccupationScaleList(Integer contractUnionScheduleOccupationId) throws Exception;

	ContractUnionScheduleOccupationScaleDto saveOrUpdateContractUnionScheduleOccupationScale(ContractUnionScheduleOccupationScaleDto occupationScaleDto) throws Exception;

	List<ContractUnionScheduleOccupationScaleDto> getContractScheduleRateByContractId(Integer contractId);

	void saveImportedScaleRates(List<ContractUnionScheduleOccupationScaleDto> occupationScaleDtoList) throws Exception;

	List<Map<String, Object>> getScaleRatebyDates(UnionOccupationDetailsComboDto unionOccupationDetailsComboDto) throws Exception;
}
