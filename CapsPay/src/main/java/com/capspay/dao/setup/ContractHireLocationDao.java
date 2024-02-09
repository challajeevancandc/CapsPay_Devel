package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.ContractHireLocationDto;
import com.capspay.model.setup.ContractHireLocation;
import com.capspay.model.system.HireLocation;

public interface ContractHireLocationDao {

	List<ContractHireLocationDto> getContractHireLocationsList(Integer contractId, Integer isAddAllLocations, Integer updateUser);

	ContractHireLocation saveOrUpdateContractHireLocation(ContractHireLocation contractHireLocation);

	HireLocation getHireLocationById(final Integer hireLocationId);

	void deleteContractHireLocation(List<ContractHireLocationDto> contractHireLocationDto);

	List<ContractHireLocationDto> getContractHireLocationsByContractIds(String contractIds);
}