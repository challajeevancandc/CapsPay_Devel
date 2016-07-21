package com.capspay.service.venueInterface.impl;

import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Pattern;

import com.capspay.dto.venueInterface.VenueInterfaceTimecardDto;

public class VenueInterfaceTimecardUtil {

	public static Map<VenueInterfaceTimecardDto, String> validateViTcList(List<VenueInterfaceTimecardDto> tcList, Integer clientId) {
		Map<VenueInterfaceTimecardDto, String> nonValid = new HashMap<VenueInterfaceTimecardDto, String>();

		// Get a list of am_occ_code/performanceType
		Set<String> codes = new HashSet<String>();
		for (VenueInterfaceTimecardDto row : tcList)
			codes.add(row.getPerformanceType());

		for (VenueInterfaceTimecardDto tcRow : tcList) {
			// Check SSN
			if (tcRow.getSsn() == null || !Pattern.matches("\\d{9}", tcRow.getSsn())) {
				nonValid.put(tcRow, "SSN Invalid");
				continue;
			}

			/*
			 * if((tcRow.get == null) || (tcRow.getIdScheduleOccupation() ==
			 * 0L)){
			 * nonValid.put(tcRow,"Performance Type "+tcRow.getPerformanceType
			 * ()+" Invalid"); continue; }
			 */

		}
		return nonValid;
	}
}
