package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.ContractUnionSchedule;

public interface ContractUnionScheduleDao {
	
//	List<Object[]> getContractUnionScheduleList(Long contractUnionId);
	
	List<ContractUnionSchedule> getContractUnionScheduleList(Long contractUnionId);

	ContractUnionSchedule saveOrUpdateContractUnionSchedule(ContractUnionSchedule contractUnionSchedule);


}
