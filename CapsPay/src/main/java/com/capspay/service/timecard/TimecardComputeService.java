package com.capspay.service.timecard;

import java.lang.reflect.InvocationTargetException;
import java.text.ParseException;
import java.util.List;

import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.model.timecard.HtgTimecardLog;

public interface TimecardComputeService {

	void processExemptTimecard(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails);

	void processNonExemptTimecard(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, List<HtgTimecardLog> htgLogList) throws ParseException, IllegalAccessException, InvocationTargetException;

	List<String> getOverlappingDays(Long timecardHeaderId, Integer projectEmployeeId, Long timecardHeaderAdjustFromId,
			Long batchId, String startOfWeek, int dayRange);

}
