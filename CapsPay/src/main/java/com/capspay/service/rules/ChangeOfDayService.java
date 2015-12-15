package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.ChangeOfDayComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ChangeOfDayDto;
import com.capspay.dto.rules.ChangeOfDayRuleDetailDto;


public interface ChangeOfDayService {

	List<ChangeOfDayComboDto> getChangeOfDayComboList() throws Exception;
	
	List<ChangeOfDayDto> getChangeOfDayList() throws Exception;
	
	List<RulesEffectiveDateComboDto> getChangeOfDayEffectiveDateList(Integer changeOfDayRuleId) throws Exception;
	
	List<ChangeOfDayRuleDetailDto> getChangeOfDayRuleDetailList(Integer changeOfDayRuleId, String effectiveDate) throws Exception;
	
	ChangeOfDayDto saveOrUpdateChangeOfDay(ChangeOfDayDto changeOfDayDto) throws Exception;
	
}
