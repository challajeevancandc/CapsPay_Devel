package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.combo.ContractTypeComboDto;
import com.capspay.dto.setup.ContractDto;

public interface ContractService {

	List<ContractDto> getContractsList() throws Exception;

	ContractDto saveOrUpdateContract(ContractDto contractDto) throws Exception;

	List<ContractComboDto> getContractComboList() throws Exception;
	
	List<ContractComboDto> getContractListByContractType(String contractType) throws Exception;

	List<ContractComboDto> getContractComboListForClient(Integer clientId, String contractType, Integer projectId) throws Exception;
	
	List<ContractComboDto> getContractComboListForHourcard(Integer clientId, String contractType, Integer projectId) throws Exception;
	
	List<ContractTypeComboDto> getContractTypeComboList(Integer clientId, Integer projectId) throws Exception;
}
