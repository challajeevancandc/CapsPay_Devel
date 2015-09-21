package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.ContractHireLocation;

public interface ContractHireLocationDao {

	List<ContractHireLocation> getContractHireLocationsList(Long contractId,String filterByParam, String orderByParam);

	void saveOrUpdateContractHireLocation(ContractHireLocation contractHireLocation);
}
