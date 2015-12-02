package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.combo.ContractTypeComboDto;
import com.capspay.dto.setup.ContractDto;

public interface ContractsService {

	List<ContractDto> getContractsList() throws Exception;

	ContractDto saveOrUpdateContract(ContractDto contractDto) throws Exception;

	List<ContractComboDto> getContractComboList(String filterByParam, String orderByParam1, String orderByParam2) throws Exception;

	List<ContractComboDto> getContractComboListForClient(Long clientId, String contractType, Long projectId) throws Exception;
	
	List<ContractTypeComboDto> getContractTypeComboList(Long clientId, Long projectId) throws Exception;
}
