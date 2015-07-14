package com.capspay.service.setup;

import java.util.List;

import com.capspay.model.setup.ContractHireLocation;

public interface ContractHireLocationService {

	List<ContractHireLocation> getContractHireLocationsList(
			String filterByParam, String orderByParam);

	void saveOrUpdateContractHireLocation(
			ContractHireLocation contractHireLocation);
}
