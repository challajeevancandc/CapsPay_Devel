package com.capspay.dao.rules;

import java.util.Date;
import java.util.List;

import com.capspay.model.rules.ChangeOfDay;
import com.capspay.model.rules.ChangeOfDayRuleDetail;

public interface ChangeOfDayDao {

	List<ChangeOfDay> getChangeOfDayComboList();
	
	List<ChangeOfDay> getChangeOfDayList();
	
	public List<ChangeOfDayRuleDetail> getChangeOfDayRulesDetails(Long changeOfDayId, Date effectiveDate);
	
	ChangeOfDay saveOrUpdateChangeOfDay(ChangeOfDay changeOfDay);
	
	ChangeOfDayRuleDetail saveOrUpdateChangeOfDayRuleDetail(ChangeOfDayRuleDetail changeOfDayRuleDetail);
}
