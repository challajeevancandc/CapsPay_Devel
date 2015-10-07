package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.ContractUnionScheduleComboDto;
import com.capspay.dto.setup.ContractUnionScheduleDto;
import com.capspay.model.setup.ContractUnionSchedule;

public interface ContractUnionScheduleDao {
	
//	List<Object[]> getContractUnionScheduleList(Long contractUnionId);
	
	List<ContractUnionScheduleDto> getContractUnionScheduleList(final Long contractUnionId);

	ContractUnionSchedule saveOrUpdateContractUnionSchedule(ContractUnionSchedule contractUnionSchedule);

	List<ContractUnionScheduleComboDto> getContractUnionScheduleComboListByUnionId(final  Long contractUnionId);

	Long checkContractUnionScheduleIsInUseOrNot(final Long contractUnionScheduleId);
}
