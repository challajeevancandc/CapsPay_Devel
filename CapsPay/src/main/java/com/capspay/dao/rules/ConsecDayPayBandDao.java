package com.capspay.dao.rules;

import java.util.Date;
import java.util.List;

import com.capspay.dto.rules.ConsecDayPayBandDetailDto;
import com.capspay.model.rules.ConsecDayPayBand;

public interface ConsecDayPayBandDao {

	List<ConsecDayPayBand> getConsecDayPayBandComboList();
	
	List<ConsecDayPayBand> getConsecDayPayBandList();
	
	ConsecDayPayBand saveOrUpdateConsecDayPayBand(ConsecDayPayBand consecDayPayBand);
	
	List<ConsecDayPayBandDetailDto> getConsecDayPayBandDetailList(Long consecutiveDayPayBandId, Date effectiveDate);
}
