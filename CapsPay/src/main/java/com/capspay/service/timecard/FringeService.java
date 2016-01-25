package com.capspay.service.timecard;

import java.util.List;

import com.capspay.dto.timecard.FringeDto;

public interface FringeService {
	
	public List<FringeDto> getTimecardFringeList( Long timecardHeaderId, Integer isShowFringesByDay, Integer isShowEmployeeFringes ) throws Exception;

}
