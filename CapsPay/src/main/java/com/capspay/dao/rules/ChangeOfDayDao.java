package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ChangeOfDayDto;
import com.capspay.dto.rules.ChangeOfDayRuleDetailDto;
import com.capspay.model.rules.ChangeOfDay;
import com.capspay.model.rules.ChangeOfDayRuleDetail;

public interface ChangeOfDayDao {

	List<ChangeOfDay> getChangeOfDayComboList();
	
	List<ChangeOfDayDto> getChangeOfDayList();
	
	List<RulesEffectiveDateComboDto> getChangeOfDayEffectiveDateList(Integer changeOfDayRuleId);
	
	public List<ChangeOfDayRuleDetailDto> getChangeOfDayRulesDetails(Integer changeOfDayRuleId, String effectiveDate);
	
	ChangeOfDay saveOrUpdateChangeOfDay(ChangeOfDay changeOfDay);
	
	ChangeOfDayRuleDetail saveOrUpdateChangeOfDayRuleDetail(ChangeOfDayRuleDetail changeOfDayRuleDetail);
}
