package com.capspay.service.timecard;

import java.util.List;

import com.capspay.dto.timecard.DeductionDto;

public interface DeductionService {

	public List<DeductionDto> getTimecardDeductionList( Long timecardHeaderId ) throws Exception;
}
