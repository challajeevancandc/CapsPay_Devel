package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.ConsecDayPayBandComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ConsecDayPayBandDetailDto;
import com.capspay.dto.rules.ConsecDayPayBandDto;

public interface ConsecDayPayBandService {

	List<ConsecDayPayBandComboDto> getConsecDayPayBandComboList() throws Exception;
	
	List<ConsecDayPayBandDto> getConsecDayPayBandList() throws Exception;
	
	ConsecDayPayBandDto saveOrUpdateConsecDayPayBand(ConsecDayPayBandDto consecDayPayBandDto) throws Exception;
	
	List<ConsecDayPayBandDetailDto> getConsecDayPayBandDetailList(Long consecutiveDayPayBandId, String effectiveDate) throws Exception;

	List<RulesEffectiveDateComboDto> getConsecDayPayBandRuleEfectiveDateList(Long consecutiveDayPayBandId) throws Exception;
}
