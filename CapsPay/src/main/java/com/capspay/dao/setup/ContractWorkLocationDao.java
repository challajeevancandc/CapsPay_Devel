package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.ContractWorkLocationDto;
import com.capspay.model.setup.ContractWorkLocation;
import com.capspay.model.system.Location;

public interface ContractWorkLocationDao {

	List<ContractWorkLocationDto> getContractWorkLocationList(Integer contractId, Integer isAddAllLocations, Integer updateUser);

	ContractWorkLocation saveOrUpdateContractWorkLocation(ContractWorkLocation contractWorkLocation);

	Location getLocationById(final Integer locationId);

	void deleteContractWorkLocation(List<ContractWorkLocationDto> contractWorkLocationDto);
}
