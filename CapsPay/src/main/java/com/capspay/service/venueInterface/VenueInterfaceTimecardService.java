package com.capspay.service.venueInterface;

import java.util.List;

import com.capspay.dto.venueInterface.VenueInterfaceTimecardDto;

public interface VenueInterfaceTimecardService {

	List<VenueInterfaceTimecardDto> getVenueInterfaceTimecardListForBatch(Long interfaceBatchId);
	
	void updateTimecardStatus(List<Long> timecardIds, String status, String message, Integer updateUser);
	
	String fnZiptoGeocode(String zipcode);
	
	public Integer deleteTimecards(Integer updateUser, Long batchId);
	
}
