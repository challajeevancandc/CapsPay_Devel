package com.capspay.dao.rules;

import java.util.Date;
import java.util.List;

import com.capspay.dto.rules.RestViolationRuleDetailDto;
import com.capspay.dto.rules.RestViolationRuleDto;
import com.capspay.model.rules.RestViolationRule;
import com.capspay.model.rules.RestViolationRuleDetail;

public interface RestViolationRuleDao {

	List<RestViolationRuleDto> getRestViolationRuleList();
	List<Object> geRestViolationRuleEffectiveDateList(final Long restViolationRuleId);
	RestViolationRuleDetailDto getRestViolationRuleDetail(Long restViolationRuleId,Date effectiveDate);
	RestViolationRule saveOrUpdateRestViolationRule(RestViolationRule restViolationRule);
	RestViolationRuleDetail saveOrUpdateRestViolationRuleDetail(RestViolationRuleDetail restViolationRuleDetail);
	
}
