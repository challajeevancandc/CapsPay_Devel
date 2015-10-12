package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.ContractUnionComboDto;
import com.capspay.dto.setup.ContractUnionDto;

public interface ContractUnionService {
	
	List<ContractUnionDto> getContractUnionList(Long contractId) throws Exception;
	
	ContractUnionDto saveOrUpdateContractUnion(ContractUnionDto contractUnionDto) throws Exception;

	List<Object[]> getMissingContractUnionComboListByContractId (final Long contractId) throws Exception;

	ContractUnionDto copyUnion(Long contractId,Long unionLocalId,Long contractIdTo,Long unionLocalIdTo,Long updateUser) throws Exception;
	
	List<ContractUnionComboDto> getContractUnionComboListByContractId(Long contractId) throws Exception;
}
