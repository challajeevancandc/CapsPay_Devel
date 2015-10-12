package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.ContractUnionBenefitDto;

public interface ContractUnionBenefitService {

	List<ContractUnionBenefitDto> getContractUnionBenefitList(final Long contractUnionId) throws Exception;

	ContractUnionBenefitDto saveOrUpdateContractUnionBenefit(ContractUnionBenefitDto contractUnionBenefitDto) throws Exception;
}
