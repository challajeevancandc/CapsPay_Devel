package com.capspay.service.timecard;

import com.capspay.dto.timecard.HourTimecardDto;

public interface HtgDeductionService {
	
	public String calculateHtgDeductions(HourTimecardDto hourTimecardDto) throws Exception;
	
}
