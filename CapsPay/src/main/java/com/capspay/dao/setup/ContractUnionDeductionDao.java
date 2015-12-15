package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.ContractUnionDeductionDto;
import com.capspay.model.setup.ContractUnionDeduction;

public interface ContractUnionDeductionDao {

	List<ContractUnionDeductionDto> getContractUnionDeductionList(Integer contractUnionId);

	ContractUnionDeduction saveOrUpdateContractUnionDeduction(ContractUnionDeduction contractUnionDeduction);
}
