package com.capspay.dao.rules;

import java.util.Date;
import java.util.List;

import com.capspay.dto.rules.ChangeOfDayRuleDetailDto;
import com.capspay.model.rules.ChangeOfDay;
import com.capspay.model.rules.ChangeOfDayRuleDetail;

public interface ChangeOfDayDao {

	List<ChangeOfDay> getChangeOfDayComboList();
	
	List<ChangeOfDay> getChangeOfDayList();
	
	List<Object> getChangeOfDayEffectiveDateList(Long changeOfDayRuleId);
	
	public List<ChangeOfDayRuleDetailDto> getChangeOfDayRulesDetails(Long changeOfDayRuleId, Date effectiveDate);
	
	ChangeOfDay saveOrUpdateChangeOfDay(ChangeOfDay changeOfDay);
	
	ChangeOfDayRuleDetail saveOrUpdateChangeOfDayRuleDetail(ChangeOfDayRuleDetail changeOfDayRuleDetail);
}
