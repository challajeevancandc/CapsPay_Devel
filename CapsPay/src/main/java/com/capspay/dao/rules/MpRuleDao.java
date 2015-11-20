package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.MpRuleDto;
import com.capspay.dto.rules.MpRuleHeaderDetailDto;
import com.capspay.dto.rules.MpRuleHeaderDto;
import com.capspay.model.rules.MpRule;
import com.capspay.model.rules.MpRuleHeader;
import com.capspay.model.rules.MpRuleHeaderDetail;

public interface MpRuleDao {

	List<MpRule> getMpRulesComboList();
	List<MpRuleDto> getMpRulesList();
	List<Object> getMpRulesEffectiveDates(Long mpRuleId);
	List<MpRuleHeaderDetailDto> getMpHeaderDetails(Long mpRuleMealId);
	
	MpRuleHeaderDto getMpHeader (Long mpRuleId, String effectiveDate);
	MpRule saveOrUpdateMpRule(MpRule mpRule);
	MpRuleHeader saveOrUpdateMpRuleHeader(MpRuleHeader mpRuleHeader);
	MpRuleHeaderDetail saveOrUpdateMpRuleHeaderDetail(MpRuleHeaderDetail mpRuleHeaderDetail);
}
