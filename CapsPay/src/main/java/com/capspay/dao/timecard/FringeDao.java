package com.capspay.dao.timecard;

import java.util.List;

import com.capspay.dto.timecard.FringeDto;

public interface FringeDao {
	
	public List<FringeDto> getTimecardFringeList(Long timecardHeaderId, Integer isShowFringesByDay, Integer isShowEmployeeFringes);
}
