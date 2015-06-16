package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.ContractDto;
public interface ContractsService {
	List<ContractDto> getContractsList();
	ContractDto saveOrUpdateContract(ContractDto contractDto);

}
