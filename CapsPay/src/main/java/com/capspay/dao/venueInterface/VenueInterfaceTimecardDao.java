package com.capspay.dao.venueInterface;

import java.util.List;

import com.capspay.dto.venueInterface.VenueInterfaceTimecardDto;

public interface VenueInterfaceTimecardDao {

	List<VenueInterfaceTimecardDto> getVenueInterfaceTimecardListForBatch(Long interfaceBatchId);
	
	void updateTimecardStatus(List<Long> timecardIds, String status, String message, Integer updateUser);
	
	String getScheduleOccupationCodeForClient(Integer contractId);
	
	String fnZiptoGeocode(String zipcode);
	
	public Integer deleteTimecards(Integer updateUser, Long batchId);
	
}
