package com.capspay.service.rules;

import java.util.Date;
import java.util.List;

import com.capspay.dto.combo.OtRuleComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.OtRuleDto;
import com.capspay.dto.rules.OtRuleHeaderDto;


public interface OtRuleService {

	List<OtRuleComboDto> getOtRuleComboList();
	List<OtRuleDto> getOtRuleList();
	List<RulesEffectiveDateComboDto> getOtRuleEffectiveDateList(Long otRuleId);
	List<OtRuleHeaderDto> getOtHeaderDetailsList(Long otRuleId, Date effectiveDate);
	
}
