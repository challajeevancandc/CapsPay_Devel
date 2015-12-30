package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ConsecDayRulesDetailDto;
import com.capspay.dto.rules.ConsecDayRuleDto;
import com.capspay.model.rules.ConsecDayRule;
import com.capspay.model.rules.ConsecDayRulesDetail;

public interface ConsecDayRulesDao {

	List<ConsecDayRule> getConsecDayRulesComboList();
	
	List<ConsecDayRuleDto> getConsecDayRuleList();
	
	ConsecDayRule saveOrUpdateConsecDayRules(ConsecDayRule consecDayRules);
	
	List<RulesEffectiveDateComboDto> getConsecDayRuleEfectiveDateList(Integer consecutiveDayRuleId);
	
	List<ConsecDayRulesDetailDto> getConsecDayRuleHeaderDetailsList(Integer consecutiveDayRuleId, String effectiveDate);
	
	ConsecDayRulesDetail saveOrUpdateConsecDayRuleHeaderDetails(ConsecDayRulesDetail consecDayRules);
	
}
