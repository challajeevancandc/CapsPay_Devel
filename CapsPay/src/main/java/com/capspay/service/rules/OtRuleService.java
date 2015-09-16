package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.OtRuleComboDto;
import com.capspay.dto.rules.OtRuleDto;


public interface OtRuleService {

	List<OtRuleComboDto> getOtRuleComboList();
	List<OtRuleDto> getOtRuleList();
}
