package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.RestViolationRuleComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.RestViolationRuleDetailDto;
import com.capspay.dto.rules.RestViolationRuleDto;

public interface RestViolationRuleService {
	List<RestViolationRuleComboDto> getRestViolationRuleComboList() throws Exception;
	List<RestViolationRuleDto> getRestViolationRuleList() throws Exception;
	List<RulesEffectiveDateComboDto> getRestViolationRuleEffectiveDateList(Long restViolationRuleId) throws Exception;
	RestViolationRuleDto saveOrUpdatRestViolationRule(RestViolationRuleDto restViolationRulesDto) throws Exception;
	RestViolationRuleDetailDto getRestViolationRuleDetailsList(final Long restViolationRuleId, String effectiveDate) throws Exception;
	
}
