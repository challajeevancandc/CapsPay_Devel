package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.ChangeOfDayRuleDetailDto;
import com.capspay.model.rules.ChangeOfDay;
import com.capspay.model.rules.ChangeOfDayRuleDetail;

public interface ChangeOfDayDao {

	List<ChangeOfDay> getChangeOfDayComboList();
	
	List<ChangeOfDay> getChangeOfDayList();
	
	List<Object> getChangeOfDayEffectiveDateList(Integer changeOfDayRuleId);
	
	public List<ChangeOfDayRuleDetailDto> getChangeOfDayRulesDetails(Integer changeOfDayRuleId, String effectiveDate);
	
	ChangeOfDay saveOrUpdateChangeOfDay(ChangeOfDay changeOfDay);
	
	ChangeOfDayRuleDetail saveOrUpdateChangeOfDayRuleDetail(ChangeOfDayRuleDetail changeOfDayRuleDetail);
}
