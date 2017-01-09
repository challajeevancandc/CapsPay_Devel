package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.SickTimeAccrualRulesDto;

public interface SickTimeAccrualRulesService {

	List<SickTimeAccrualRulesDto> getSickTimeAccrualRulesList() throws Exception;

	SickTimeAccrualRulesDto saveOrUpdateSickTimeAccrualRules(SickTimeAccrualRulesDto sickTimeAccrualRulesDto) throws Exception;
	
	List<SickTimeAccrualRulesDto> getSickTimeAccrualRulesComboList() throws Exception;
}
