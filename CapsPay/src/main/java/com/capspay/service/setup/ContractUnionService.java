package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.ContractUnionComboDto;
import com.capspay.dto.setup.ContractUnionDto;

public interface ContractUnionService {
	
	List<ContractUnionDto> getContractUnionList(Long contractId);
	
	ContractUnionDto saveOrUpdateContractUnion(ContractUnionDto contractUnionDto);

	List<Object[]> getMissingContractUnionComboListByContractId (final Long contractId);

	ContractUnionDto copyUnion(Long contractId,Long unionLocalId,Long contractIdTo,Long unionLocalIdTo,Long updateUser);
	
	List<ContractUnionComboDto> getContractUnionComboListByContractId(Long contractId);
}
