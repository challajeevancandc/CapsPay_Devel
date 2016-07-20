package com.capspay.service.venueInterface;

import com.capspay.dto.venueInterface.VenueInterfaceBatchDto;

public interface VenueInterfaceBatchService {

	VenueInterfaceBatchDto getVenueInterfaceBatch(Long interfaceBatchId);
	
	void updateBatchStatus(VenueInterfaceBatchDto venueInterfaceBatchDto);
	
	VenueInterfaceBatchDto saveOrUpdateVenueInterfaceBatch(VenueInterfaceBatchDto venueInterfaceBatchDto);
}
