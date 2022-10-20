package com.capspay.service.timecard;

import java.lang.reflect.InvocationTargetException;
import java.text.ParseException;
import java.util.List;

import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.OverlapingDaysDto;

public interface TimecardComputeService {

	void processExemptTimecard(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails);

	void processNonExemptTimecard(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails) throws ParseException, IllegalAccessException, InvocationTargetException;

	List<OverlapingDaysDto> getOverlappingDays(Long timecardHeaderId, Integer projectEmployeeId, Long timecardHeaderAdjustFromId,
			Long batchId, String startOfWeek, int dayRange,int employeeId);

}
