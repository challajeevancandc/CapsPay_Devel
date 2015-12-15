package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.ContractUnionScheduleComboDto;
import com.capspay.dto.setup.ContractUnionScheduleDto;
import com.capspay.model.setup.ContractUnionSchedule;

public interface ContractUnionScheduleDao {

	List<ContractUnionScheduleDto> getContractUnionScheduleList(final Integer contractUnionId);

	ContractUnionSchedule saveOrUpdateContractUnionSchedule(ContractUnionSchedule contractUnionSchedule);

	List<ContractUnionScheduleComboDto> getContractUnionScheduleComboListByUnionId(final Integer contractUnionId);

	Integer checkContractUnionScheduleIsInUseOrNot(final Integer contractUnionScheduleId);
}
