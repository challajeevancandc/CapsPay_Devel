package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.ContractUnionScheduleOccupationScaleDto;

public interface ContractUnionScheduleOccupationScaleService {

	List<ContractUnionScheduleOccupationScaleDto> getContractUnionScheduleOccupationScaleList(Long contractUnionScheduleOccupationId) throws Exception;

	ContractUnionScheduleOccupationScaleDto saveOrUpdateContractUnionScheduleOccupationScale(ContractUnionScheduleOccupationScaleDto occupationScaleDto) throws Exception;
}
