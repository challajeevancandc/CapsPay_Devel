package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.FringeRuleComboDto;
import com.capspay.dto.rules.FringeRuleDto;

public interface FringeRuleService {

	List<FringeRuleDto> getFringeRuleList() throws Exception;

	FringeRuleDto saveOrUpdateFringeRule(FringeRuleDto fringeRuleDto) throws Exception;
	
	List<FringeRuleComboDto> getFringeRuleComboList() throws Exception;
}
