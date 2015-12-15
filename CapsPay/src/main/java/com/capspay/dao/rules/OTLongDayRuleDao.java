package com.capspay.dao.rules;

import java.util.Date;
import java.util.List;

import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.OtLongDayRuleDetailDto;
import com.capspay.dto.rules.OtLongDayRuleDto;
import com.capspay.model.rules.OtLongDayRule;
import com.capspay.model.rules.OtLongDayRuleDetail;

public interface OTLongDayRuleDao {

	List<OtLongDayRule> getOTLongDayRuleComboList();
	
	List<OtLongDayRuleDto> getOTLongDayRuleList();
	
	List<RulesEffectiveDateComboDto> getOtLongDayRuleEfectiveDateList(Integer otLongDayRuleId);
	
	List<OtLongDayRuleDetailDto> getOTLongDayRuleDetailList(Date effectiveDate, Integer otLongDayRuleId);
	
	OtLongDayRule saveOrUpdateOtLongDayRule(OtLongDayRule otLongDayRule);
	
	OtLongDayRuleDetail saveOrUpdateOtLongDayRuleDetail(OtLongDayRuleDetail otLongDayRuleDetail);
}
