package com.capspay.dao.venueInterface;

import java.util.List;
import java.util.Map;

import com.capspay.dto.setup.OfficeDto;
import com.capspay.dto.system.LocationDto;
import com.capspay.dto.system.TrackingKeySetDto;
import com.capspay.dto.timecard.PayTypeDto;
import com.capspay.dto.venueInterface.VenueInterfaceTimecardDto;
import com.capspay.utils.VenueInterfaceStatusEnum;

public interface VenueInterfaceTimecardDao {

	List<VenueInterfaceTimecardDto> getVenueInterfaceTimecardListForBatch(Long interfaceBatchId);
	
	void updateTimecardStatus(List<Long> timecardIds, VenueInterfaceStatusEnum status, String message, Integer updateUser);
	
	String getScheduleOccupationCodeForClient(Integer contractId);
	
	String getGeocode(String zipcode);
	
    Integer deleteTimecards(Integer updateUser, Long batchId);
    
    List<PayTypeDto> getPayTypeListForPayTypes(List<String> payTypes);
    
    LocationDto getLocationByState(String state);
    
    OfficeDto getOffceByAbrev(String abrev);
    
    TrackingKeySetDto getTrackingKeySetByProject(Integer projectId);
    
    void updateTimecardHeaderTotals(Long timecardHeaderId);
    
    List<Map<String, String>> getVenueInterfaceTimecardTaxOverrideDataByBatch(Long interfaceBatchId);

    Integer fetchReportGroupId(Integer projectId) throws Exception;

    List<Integer> getInterfaceBatchIds();
    
}
