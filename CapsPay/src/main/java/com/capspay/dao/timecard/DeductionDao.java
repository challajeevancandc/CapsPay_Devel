package com.capspay.dao.timecard;

import java.util.List;

import com.capspay.dto.timecard.DeductionDto;

public interface DeductionDao {
	
	public List<DeductionDto> getTimecardDeductionList(Long timecardHeaderId);
	
}
