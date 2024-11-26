package com.capspay.service.rules;

import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.FringeLineDetailWelfareDaysDto;
import com.capspay.dto.rules.FringeRuleLineDetailDto;
import com.capspay.dto.rules.FringeRuleLineDto;

import java.util.List;

public interface FringeRuleLineService {

	List<FringeRuleLineDto> getFringeRuleLineList(Integer fringeRuleId) throws Exception;

	FringeRuleLineDetailDto getFringeRuleLineDetails(Integer fringeLineId, String effectiveDate) throws Exception;

	FringeRuleLineDto saveOrUpdateFringeRuleLine(FringeRuleLineDto fringeRuleLineDto) throws Exception;
	
	List<RulesEffectiveDateComboDto> getOtRuleEffectiveDateList(Integer fringeLineId) throws Exception;
	
	List<FringeRuleLineDetailDto> getFringeRuleLineDetailList(Integer fringeLineId) throws Exception;
	
	List<FringeRuleLineDto> getFringeRuleLines(Integer fringeRuleId) throws Exception;
	
	List<FringeLineDetailWelfareDaysDto> getFringeLineDetailWelfareDays(Integer fringeLineDetailId) throws Exception;

	FringeRuleLineDetailDto saveOrUpdateWelfareDays(FringeRuleLineDetailDto fringeRuleLineDetailDto) throws Exception;

}
