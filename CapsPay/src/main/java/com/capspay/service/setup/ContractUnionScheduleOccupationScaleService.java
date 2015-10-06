package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.ContractUnionScheduleOccupationScaleDto;

public interface ContractUnionScheduleOccupationScaleService {

	List<ContractUnionScheduleOccupationScaleDto> getContractUnionScheduleOccupationScaleList(
			Long contractUnionScheduleOccupationId);

	ContractUnionScheduleOccupationScaleDto saveOrUpdateContractUnionScheduleOccupationScale(
			ContractUnionScheduleOccupationScaleDto occupationScaleDto);
}
