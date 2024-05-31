package com.capspay.service.venueInterface;

import java.util.List;
import java.util.Map;

import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.venueInterface.VenueInterfaceBatchDto;
import com.capspay.dto.venueInterface.VenueInterfaceJobDto;
import com.capspay.model.batch.TaxOverride;
import com.capspay.utils.VenueInterfaceStatusEnum;

public interface VenueInterfaceUtilService {

	void updateBatchStatus(VenueInterfaceBatchDto batch) throws Exception;
	void processVenueEmployees(VenueInterfaceJobDto job) throws Exception;
	List<TimeCardMessageDto> processVenueTimecards(VenueInterfaceJobDto job) throws Exception;
	void saveOrUpdateTaxOverrideAmount (List<Map<String, String>> results, Long timecardHeaderId, String ssn) throws Exception;
	void updateTimecardStatus (List<Long> timecardIds, VenueInterfaceStatusEnum status, String message, Integer updateUser) throws Exception;
}
