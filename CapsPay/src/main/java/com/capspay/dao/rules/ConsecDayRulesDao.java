package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ConsecDayRulesDetailDto;
import com.capspay.dto.rules.ConsecDayRulesDto;
import com.capspay.model.rules.ConsecDayRules;
import com.capspay.model.rules.ConsecDayRulesDetail;

public interface ConsecDayRulesDao {

	List<ConsecDayRules> getConsecDayRulesComboList();
	
	List<ConsecDayRulesDto> getConsecDayRuleList();
	
	ConsecDayRules saveOrUpdateConsecDayRules(ConsecDayRules consecDayRules);
	
	List<RulesEffectiveDateComboDto> getConsecDayRuleEfectiveDateList(Integer consecutiveDayRuleId);
	
	List<ConsecDayRulesDetailDto> getConsecDayRuleHeaderDetailsList(Integer consecutiveDayRuleId, String effectiveDate);
	
	ConsecDayRulesDetail saveOrUpdateConsecDayRuleHeaderDetails(ConsecDayRulesDetail consecDayRules);
	
}
