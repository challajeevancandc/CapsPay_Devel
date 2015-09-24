package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.ContractHireLocationDto;

public interface ContractHireLocationService {

	List<ContractHireLocationDto> getContractHireLocationsList(Long contractId);

	ContractHireLocationDto saveOrUpdateContractHireLocation(ContractHireLocationDto contractHireLocationDto);
}
