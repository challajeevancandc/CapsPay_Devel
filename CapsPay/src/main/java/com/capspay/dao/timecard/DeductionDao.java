package com.capspay.dao.timecard;

import java.util.List;

import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.model.batch.TimecardDeduction;

public interface DeductionDao {
	
	public List<TimecardDeductionDto> getTimecardDeductionList(Long timecardHeaderId);
	
	public List<DeductionTypeComboDto> getTimecardDeductionTypeComboList(String deductionTypeSearch, Integer isBillableDeduction);
	
	public TimecardDeduction saveOrUpdateTimecardDeduction(TimecardDeduction timecardDeduction);
	
}
