package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.MPRulesComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.MPRulesDto;

public interface MPRulesService {

	List<MPRulesComboDto> getMPRulesComboList();

	List<MPRulesDto> getMPRulesList();

	List<RulesEffectiveDateComboDto> getMPRulesEffectiveDateList(Long mpRuleId);
}
