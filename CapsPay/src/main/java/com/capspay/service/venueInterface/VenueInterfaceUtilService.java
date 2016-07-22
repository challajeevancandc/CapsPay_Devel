package com.capspay.service.venueInterface;

import com.capspay.dto.venueInterface.VenueInterfaceJobDto;

public interface VenueInterfaceUtilService {

	void processVenueInterfaceJob(VenueInterfaceJobDto job) throws Exception;
	void processVenueEmployees(VenueInterfaceJobDto job) throws Exception;
	void processVenueTimecards(VenueInterfaceJobDto job) throws Exception;
}
