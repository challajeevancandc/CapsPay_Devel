package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.ContractWorkLocation;
import com.capspay.model.system.Location;

public interface ContractWorkLocationDao {

	List<ContractWorkLocation> getContractWorkLocationList(Integer contractId);

	ContractWorkLocation saveOrUpdateContractWorkLocation(ContractWorkLocation contractWorkLocation);

	Location getLocationById(final Integer locationId);
}
