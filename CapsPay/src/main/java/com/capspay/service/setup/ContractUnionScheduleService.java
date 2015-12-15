package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.ContractUnionScheduleComboDto;
import com.capspay.dto.setup.ContractUnionScheduleDto;

public interface ContractUnionScheduleService {
	
	List<ContractUnionScheduleDto> getContractUnionScheduleList(Integer contractUnionId) throws Exception;

	ContractUnionScheduleDto saveOrUpdateContractUnionSchedule(ContractUnionScheduleDto contractUnionScheduleDto) throws Exception;

	List<ContractUnionScheduleComboDto> getContractUnionScheduleComboListByUnionId(Integer contractUnionId) throws Exception;
}
