package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.ContractUnionScheduleOccupationComboDto;
import com.capspay.dto.setup.ContractUnionScheduleOccupationDto;

public interface ContractUnionScheduleOccupationService {

	List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationComboListByScheduleId(final Long contractUnionScheduleId);
	List<ContractUnionScheduleOccupationDto> getContractUnionScheduleOccupationList(final Long contractUnionScheduleId, final int isActive);
	ContractUnionScheduleOccupationDto saveOrUpdateContractUnionScheduleOccupation(ContractUnionScheduleOccupationDto contractUnionScheduleOccupationDto);
}
