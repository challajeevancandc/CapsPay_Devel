package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.FringeRuleLineDetailDto;
import com.capspay.dto.rules.FringeRuleLineDto;

public interface FringeRuleLineService {

	List<FringeRuleLineDto> getFringeRuleLineList(Integer fringeRuleId) throws Exception;

	FringeRuleLineDetailDto getFringeRuleLineDetails(Integer fringeLineId, String effectiveDate) throws Exception;

	FringeRuleLineDto saveOrUpdateFringeRuleLine(FringeRuleLineDto fringeRuleLineDto) throws Exception;
	
	List<RulesEffectiveDateComboDto> getOtRuleEffectiveDateList(Integer fringeLineId) throws Exception;
	
	List<FringeRuleLineDetailDto> getFringeRuleLineDetailList(Integer fringeLineId) throws Exception;
	
	List<FringeRuleLineDto> getFringeRuleLines(Integer fringeRuleId) throws Exception;
	
	

}
