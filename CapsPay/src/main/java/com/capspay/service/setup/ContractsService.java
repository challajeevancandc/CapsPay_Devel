package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.setup.ContractDto;

public interface ContractsService {

	List<ContractDto> getContractsList(Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter);

	ContractDto saveOrUpdateContract(ContractDto contractDto);

	Long getTotalContracts(String filter);

	List<ContractComboDto> getContractComboList(String filterByParam,
			String orderByParam1, String orderByParam2);
}
