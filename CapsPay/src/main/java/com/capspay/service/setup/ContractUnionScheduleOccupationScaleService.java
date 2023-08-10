package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.ContractUnionScheduleOccupationScaleDto;
import com.capspay.dto.setup.UnionOccupationDetailsComboDto;

public interface ContractUnionScheduleOccupationScaleService {

	List<ContractUnionScheduleOccupationScaleDto> getContractUnionScheduleOccupationScaleList(Integer contractUnionScheduleOccupationId) throws Exception;

	ContractUnionScheduleOccupationScaleDto saveOrUpdateContractUnionScheduleOccupationScale(ContractUnionScheduleOccupationScaleDto occupationScaleDto) throws Exception;

	List<ContractUnionScheduleOccupationScaleDto> getContractScheduleRateByContractId(Integer contractId);

	void saveImportedScaleRates(List<ContractUnionScheduleOccupationScaleDto> occupationScaleDtoList) throws Exception;

	List<UnionOccupationDetailsComboDto> getUnionOccupationDetails(UnionOccupationDetailsComboDto unionOccupationDetailsComboDto) throws Exception;
}
