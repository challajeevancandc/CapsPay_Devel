package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.ContractUnionScheduleOccupationComboDto;
import com.capspay.dto.setup.ContractUnionScheduleOccupationDto;
import com.capspay.dto.setup.ContractUnionScheduleOccupationSearchDto;
import com.capspay.model.setup.ContractUnionScheduleOccupation;

public interface ContractUnionScheduleOccupationDao {

	List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationComboListByScheduleId(Long contractUnionScheduleId);

	List<ContractUnionScheduleOccupationDto> getContractUnionScheduleOccupationList(final Long contractUnionScheduleId, final int isActive);
	
	ContractUnionScheduleOccupation saveOrUpdateContractUnionScheduleOccupation(ContractUnionScheduleOccupation contractUnionScheduleOccupation);
	
	String checkScheduleOccupationInUseInPayCard(final Long contractUnionScheduleOccupationId);
	
	String checkScheduleOccupationInUseOnDay(final Long contractUnionScheduleOccupationId);
	
	List<ContractUnionScheduleOccupationSearchDto> getContractUnionScheduleOccupationListByColumns(String occupationCode, String description);
}
