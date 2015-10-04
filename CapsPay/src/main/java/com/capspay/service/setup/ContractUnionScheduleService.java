package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.ContractUnionScheduleDto;

public interface ContractUnionScheduleService {
	
	List<ContractUnionScheduleDto> getContractUnionScheduleList(Long contractUnionId);

	ContractUnionScheduleDto saveOrUpdateContractUnionSchedule(ContractUnionScheduleDto contractUnionScheduleDto);


}
