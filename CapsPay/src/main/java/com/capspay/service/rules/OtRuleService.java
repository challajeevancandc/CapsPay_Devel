package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.OtRuleComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.OtRuleDto;
import com.capspay.dto.rules.OtRuleHeaderDto;


public interface OtRuleService {
	
	List<OtRuleComboDto> getOtRuleComboList() throws Exception;

	List<OtRuleDto> getOtRuleList() throws Exception;
	
	List<RulesEffectiveDateComboDto> getOtRuleEffectiveDateList(Integer otRuleId) throws Exception;
	
	OtRuleHeaderDto getOtHeaderDetailsList(Integer otRuleId, String effectiveDate) throws Exception;
	
	OtRuleDto saveOrUpdateOtRule(OtRuleDto otRuleDto) throws Exception;
	
//	OtRuleMultiplierDto saveOrUpdateOtRuleMultiplier(OtRuleMultiplierDto otRuleMultiplierDto) throws Exception;
}
