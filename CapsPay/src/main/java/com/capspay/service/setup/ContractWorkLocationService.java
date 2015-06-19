package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.ContractWorkLocationDto;
import com.capspay.model.setup.ContractWorkLocation;

public interface ContractWorkLocationService {

	List<ContractWorkLocationDto> getContractWorkLocationsList(int id,
			String filterByParam, String orderByParam);

	ContractWorkLocationDto saveOrUpdateContractWorkLocation(
			ContractWorkLocationDto contractWorkLocationDto);
	
}
