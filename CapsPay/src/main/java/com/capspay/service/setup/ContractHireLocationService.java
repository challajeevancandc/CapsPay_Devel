package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.ContractHireLocationDto;

public interface ContractHireLocationService {

	List<ContractHireLocationDto> getContractHireLocationsList(Integer contractId, Integer isAddAllLocations, Integer updateUser) throws Exception;

	ContractHireLocationDto saveOrUpdateContractHireLocation(ContractHireLocationDto contractHireLocationDto) throws Exception;

	String deleteContractHireLocation(List<ContractHireLocationDto> contractHireLocationDto);
}
