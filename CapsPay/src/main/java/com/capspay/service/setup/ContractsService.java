package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.ContractDto;

public interface ContractsService {
	List<ContractDto> getContractsList(Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter);

	ContractDto saveOrUpdateContract(ContractDto contractDto);

	Long getTotalContracts(String filter);
}
