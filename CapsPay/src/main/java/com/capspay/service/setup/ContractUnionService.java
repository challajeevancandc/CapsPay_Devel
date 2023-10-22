package com.capspay.service.setup;

import java.util.List;
import java.util.Map;

import com.capspay.dto.combo.ContractUnionComboDto;
import com.capspay.dto.setup.ContractUnionDto;

public interface ContractUnionService {
	
	List<ContractUnionDto> getContractUnionList(Integer contractId) throws Exception;
	
	ContractUnionDto saveOrUpdateContractUnion(ContractUnionDto contractUnionDto) throws Exception;

	List<ContractUnionComboDto> getMissingContractUnionComboListByContractId (final Integer contractId) throws Exception;

	ContractUnionDto copyUnion(Integer contractId,Integer unionLocalId,Integer contractIdTo,Integer unionLocalIdTo,Integer updateUser) throws Exception;
	
	List<ContractUnionComboDto> getContractUnionComboListByContractId(Integer contractId) throws Exception;

	String deleteContractUnion(List<ContractUnionDto> contractUnionDto);

	void checkContractUnionInUse(List<ContractUnionDto> contractUnionDto) throws Exception;
}
