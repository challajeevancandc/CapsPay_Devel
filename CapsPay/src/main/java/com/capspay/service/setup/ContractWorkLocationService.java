package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.ContractWorkLocationDto;

public interface ContractWorkLocationService {

	List<ContractWorkLocationDto> getContractWorkLocationsList(int id,
			String filterByParam, String orderByParam);

	ContractWorkLocationDto saveOrUpdateContractWorkLocation(
			ContractWorkLocationDto contractWorkLocationDto);
	
}
