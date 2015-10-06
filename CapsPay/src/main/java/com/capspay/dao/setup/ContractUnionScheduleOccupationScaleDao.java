package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.ContractUnionScheduleOccupationScale;

public interface ContractUnionScheduleOccupationScaleDao {

	List<ContractUnionScheduleOccupationScale> getContractUnionScheduleOccupationScaleList(
			Long contractUnionScheduleOccupationId);

	ContractUnionScheduleOccupationScale saveOrUpdateContractUnionScheduleOccupationScale(
			ContractUnionScheduleOccupationScale occupationScale);
}
