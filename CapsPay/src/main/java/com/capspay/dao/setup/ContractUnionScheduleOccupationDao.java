package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.ContractUnionScheduleOccupationComboDto;

public interface ContractUnionScheduleOccupationDao {

	List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationComboListByScheduleId(Long contractUnionScheduleId);
}
