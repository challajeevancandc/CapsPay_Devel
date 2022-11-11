package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.ContractWorkLocationDto;

public interface ContractWorkLocationService {

	List<ContractWorkLocationDto> getContractWorkLocationList(Integer contractId, Integer isAddAllLocations, Integer updateUser) throws Exception;

	ContractWorkLocationDto saveOrUpdateContractWorkLocation(ContractWorkLocationDto contractWorkLocationDto) throws Exception;

	String deleteContractWorkLocation(List<ContractWorkLocationDto> contractWorkLocationDto);
}
