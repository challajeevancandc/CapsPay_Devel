package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.ContractUnionScheduleOccupationComboDto;

public interface ContractUnionScheduleOccupationService {

	List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationComboListByScheduleId(
			Long contractUnionScheduleId);
}
