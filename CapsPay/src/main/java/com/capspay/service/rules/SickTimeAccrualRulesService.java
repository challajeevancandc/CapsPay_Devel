package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.SickTimeAccrualRulesDto;

public interface SickTimeAccrualRulesService {

	List<SickTimeAccrualRulesDto> getSickTimeAccrualRulesList();

	SickTimeAccrualRulesDto saveOrUpdateSickTimeAccrualRules(SickTimeAccrualRulesDto sickTimeAccrualRulesDto);
}
