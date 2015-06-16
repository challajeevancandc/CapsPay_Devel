package com.capspay.service.setup;

import java.util.List;

import com.capspay.model.setup.ContractWorkLocation;
public interface ContractWorkLocationService {

	List<ContractWorkLocation> getContractWorkLocationsList(String filterByParam,String orderByParam);
	void saveOrUpdateContractWorkLocation(ContractWorkLocation contractWorkLocation);
}
