package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.ConsecDayRulesComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ConsecDayRulesDetailDto;
import com.capspay.dto.rules.ConsecDayRulesDto;

public interface ConsecDayRulesService {

	List<ConsecDayRulesComboDto> getConsecDayRulesComboList() throws Exception;
	
	List<ConsecDayRulesDto> getConsecDayRuleList() throws Exception;
	
	ConsecDayRulesDto saveOrUpdateConsecDayRules(ConsecDayRulesDto consecDayRulesDto) throws Exception;

	List<RulesEffectiveDateComboDto> getConsecDayRuleEfectiveDateList(Integer consecutiveDayRuleId) throws Exception;
	
	List<ConsecDayRulesDetailDto> getConsecDayRuleHeaderDetailsList(Integer consecutiveDayRuleId, String effectiveDate) throws Exception;
}
