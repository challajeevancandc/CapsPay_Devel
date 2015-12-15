package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.MPRulesComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.MpRuleDto;
import com.capspay.dto.rules.MpRuleHeaderDto;

public interface MpRuleService {

	List<MPRulesComboDto> getMPRulesComboList() throws Exception;

	List<MpRuleDto> getMPRulesList() throws Exception;

	List<RulesEffectiveDateComboDto> getMPRulesEffectiveDates(Integer mpRuleId) throws Exception;

	MpRuleHeaderDto getMpHeaderDetailsList(Integer mpRuleId, String effectiveDate) throws Exception;

	MpRuleDto saveOrUpdateMpRule(MpRuleDto mpRuleDto) throws Exception;

}
