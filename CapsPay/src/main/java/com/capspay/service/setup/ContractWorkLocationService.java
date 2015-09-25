package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.ContractWorkLocationDto;

public interface ContractWorkLocationService {

	List<ContractWorkLocationDto> getContractWorkLocationList(Long contractId);

	ContractWorkLocationDto saveOrUpdateContractWorkLocation(ContractWorkLocationDto contractWorkLocationDto);
}
