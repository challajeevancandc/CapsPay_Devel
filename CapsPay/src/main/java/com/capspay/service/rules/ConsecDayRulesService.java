package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.ConsecDayRulesComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ConsecDayRulesDetailDto;
import com.capspay.dto.rules.ConsecDayRuleDto;

public interface ConsecDayRulesService {

	List<ConsecDayRulesComboDto> getConsecDayRulesComboList() throws Exception;
	
	List<ConsecDayRuleDto> getConsecDayRuleList() throws Exception;
	
	ConsecDayRuleDto saveOrUpdateConsecDayRules(ConsecDayRuleDto consecDayRulesDto) throws Exception;

	List<RulesEffectiveDateComboDto> getConsecDayRuleEfectiveDateList(Integer consecutiveDayRuleId) throws Exception;
	
	List<ConsecDayRulesDetailDto> getConsecDayRuleHeaderDetailsList(Integer consecutiveDayRuleId, String effectiveDate) throws Exception;
}
