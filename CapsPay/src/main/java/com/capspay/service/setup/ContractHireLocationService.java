package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.ContractHireLocationDto;
import com.capspay.model.setup.ContractHireLocation;

public interface ContractHireLocationService {

	List<ContractHireLocationDto> getContractHireLocationsList(Long contractId, String filterByParam, String orderByParam);

	void saveOrUpdateContractHireLocation(ContractHireLocation contractHireLocation);
}
