package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.ContractUnionScheduleOccupationScaleDto;
import com.capspay.dto.setup.UnionOccupationDetailsComboDto;
import com.capspay.model.setup.ContractUnionScheduleOccupationScale;

public interface ContractUnionScheduleOccupationScaleDao {

	List<ContractUnionScheduleOccupationScale> getContractUnionScheduleOccupationScaleList(Integer contractUnionScheduleOccupationId);

	ContractUnionScheduleOccupationScale saveOrUpdateContractUnionScheduleOccupationScale(ContractUnionScheduleOccupationScale occupationScale);

	List<ContractUnionScheduleOccupationScaleDto> getContractScheduleRateByContractId(Integer contractId);

	List<UnionOccupationDetailsComboDto> getUnionOccupationDetails(UnionOccupationDetailsComboDto unionOccupationDetailsComboDto) throws Exception;
}
