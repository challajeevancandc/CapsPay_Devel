package com.capspay.service.timecard;

import java.util.Map;

import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.model.common.TcHtgLog;

public interface HtgDeductionService {
	
	public String calculateHtgDeductions(HourTimecardDto hourTimecardDto,Map<String,TcHtgLog> htgLog) throws Exception;
	
}
