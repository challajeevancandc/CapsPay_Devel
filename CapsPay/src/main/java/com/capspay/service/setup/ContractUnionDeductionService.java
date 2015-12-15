package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.ContractUnionDeductionDto;

public interface ContractUnionDeductionService {

	List<ContractUnionDeductionDto> getContractUnionDeductionList(final Integer contractUnionId) throws Exception;

	ContractUnionDeductionDto saveOrUpdateContractUnionDeduction(ContractUnionDeductionDto contractUnionDeductionDto) throws Exception;
}
