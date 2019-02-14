package com.capspay.service.venueInterface;

import java.util.List;

import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.venueInterface.VenueInterfaceJobDto;

public interface VenueInterfaceUtilService {

	List<TimeCardMessageDto> processVenueInterfaceJob(VenueInterfaceJobDto job) throws Exception;
	void processVenueEmployees(VenueInterfaceJobDto job) throws Exception;
	List<TimeCardMessageDto> processVenueTimecards(VenueInterfaceJobDto job) throws Exception;
}
