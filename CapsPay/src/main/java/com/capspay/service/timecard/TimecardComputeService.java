package com.capspay.service.timecard;

import java.lang.reflect.InvocationTargetException;
import java.text.ParseException;

import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;

public interface TimecardComputeService {

	void processExemptTimecard(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails);

	void processNonExemptTimecard(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails) throws ParseException, IllegalAccessException, InvocationTargetException;

}
