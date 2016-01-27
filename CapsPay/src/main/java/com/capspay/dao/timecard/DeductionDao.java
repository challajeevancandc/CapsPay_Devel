package com.capspay.dao.timecard;

import java.util.List;

import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.dto.timecard.DeductionDto;

public interface DeductionDao {
	
	public List<DeductionDto> getTimecardDeductionList(Long timecardHeaderId);
	
	public List<DeductionTypeComboDto> getTimecardDeductionTypeComboList(String deductionTypeSearch, Integer isBillableDeduction);
	
}
