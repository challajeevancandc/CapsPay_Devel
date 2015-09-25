package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.ContractWorkLocation;
import com.capspay.model.system.Location;

public interface ContractWorkLocationDao {
	
	List<ContractWorkLocation> getContractWorkLocationList(Long contractId);

	ContractWorkLocation saveOrUpdateContractWorkLocation(ContractWorkLocation contractWorkLocation);
	
	Location getLocationById(final Long locationId);
}
