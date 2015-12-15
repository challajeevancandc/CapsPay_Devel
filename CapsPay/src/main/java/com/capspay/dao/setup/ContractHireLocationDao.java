package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.ContractHireLocation;
import com.capspay.model.system.HireLocation;

public interface ContractHireLocationDao {

	List<ContractHireLocation> getContractHireLocationsList(Integer contractId);

	ContractHireLocation saveOrUpdateContractHireLocation(ContractHireLocation contractHireLocation);

	HireLocation getHireLocationById(final Integer hireLocationId);
}
