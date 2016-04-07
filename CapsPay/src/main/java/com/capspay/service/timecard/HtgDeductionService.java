package com.capspay.service.timecard;

import com.capspay.dto.timecard.DeductionDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.PaycardDataDto;

public interface HtgDeductionService {
	
	public void calculateHtgDeductions(HourTimecardDto hourTimecardDto);
	
	void calculateDeductions(DeductionDto deductionDto, PaycardDataDto paycardDataDto);
	
	void saveOrUpdateTimecardDeductions(PaycardDataDto paycardDataDto, DeductionDto deductionDto);
	
}
