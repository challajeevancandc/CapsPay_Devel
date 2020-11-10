package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.ContractUnionBenefit;
import com.capspay.dto.setup.ContractUnionBenefitDto;
import com.capspay.model.setup.BenefitGroup;

public interface ContractUnionBenefitDao {

	List<ContractUnionBenefitDto> getContractUnionBenefitList(final Integer contractUnionId);

	ContractUnionBenefit saveOrUpdateContractUnionBenefit(ContractUnionBenefit contractUnionBenefit);

	BenefitGroup getBenefitGroupById(final Integer benefitGroupId);
}
