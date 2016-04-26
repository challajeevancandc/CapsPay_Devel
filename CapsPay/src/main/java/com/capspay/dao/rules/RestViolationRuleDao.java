package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.RestViolationRuleDetailDto;
import com.capspay.dto.rules.RestViolationRuleDto;
import com.capspay.model.rules.RestViolationRule;
import com.capspay.model.rules.RestViolationRuleDetail;

public interface RestViolationRuleDao {

	List<RestViolationRuleDto> getRestViolationRuleList();
	List<RulesEffectiveDateComboDto> geRestViolationRuleEffectiveDateList(final Integer restViolationRuleId);
	RestViolationRuleDetailDto getRestViolationRuleDetail(Integer restViolationRuleId,String effectiveDate);
	RestViolationRule saveOrUpdateRestViolationRule(RestViolationRule restViolationRule);
	RestViolationRuleDetail saveOrUpdateRestViolationRuleDetail(RestViolationRuleDetail restViolationRuleDetail);
	
}
