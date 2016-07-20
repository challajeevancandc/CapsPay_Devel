package com.capspay.dao.venueInterface;

import com.capspay.dto.venueInterface.VenueInterfaceBatchDto;
import com.capspay.model.VenueInterface.VenueInterfaceBatch;

public interface VenueInterfaceBatchDao {

	VenueInterfaceBatchDto getVenueInterfaceBatch(Long interfaceBatchId);
	
	void updateBatchStatus(VenueInterfaceBatchDto venueInterfaceBatchDto);
	
	VenueInterfaceBatch saveOrUpdateVenueInterfaceBatch(VenueInterfaceBatch venueInterfaceBatch);
}
