package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.ContractWorkLocation;

public interface ContractWorkLocationDao {

	List<ContractWorkLocation> getContractWorkLocationsList(int contractId,
			String filterByParam, String orderByParam);

	ContractWorkLocation saveOrUpdateContractWorkLocation(
			ContractWorkLocation contractWorkLocation);
}
