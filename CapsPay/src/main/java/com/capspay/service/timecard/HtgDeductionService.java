package com.capspay.service.timecard;

import com.capspay.dto.timecard.HourTimecardDto;

public interface HtgDeductionService {
	
	public void calculateHtgDeductions(HourTimecardDto hourTimecardDto);
	
//	void calculateDeductions(DeductionDto deductionDto, PaycardDataDto paycardDataDto);
	
}
