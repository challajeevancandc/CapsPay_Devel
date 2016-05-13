package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.OtRuleHeaderDetailDto;
import com.capspay.dto.rules.OtRuleHeaderDto;
import com.capspay.dto.rules.OtRuleMultiplierDetailDto;
import com.capspay.model.rules.OtRule;
import com.capspay.model.rules.OtRuleHeader;
import com.capspay.model.rules.OtRuleHeaderDetail;
import com.capspay.model.rules.OtRuleMultiplier;
import com.capspay.model.rules.OtRuleMultiplierDetail;

public interface OtRuleDao {
	
	List<OtRule> getOTRuleList();
	
	List<Object> getOtRuleEffectiveDateList(Integer otRuleId);
	
	List<OtRuleHeaderDetailDto> getOtHeaderDetails(Integer otRuleHeaderId);
	
	OtRuleHeaderDto getOtHeader(Integer otRuleId, String effectiveDate);
	
	OtRule saveOrUpdateOtRule(OtRule otRule);
	
	OtRuleHeader saveOrUpdateOtRuleHeader(OtRuleHeader otRuleHeader);
	
	OtRuleHeaderDetail saveOrUpdateOtRuleHeaderDetail(OtRuleHeaderDetail otRuleHeaderDetail);
	
	List<OtRuleMultiplierDetailDto> getOtDetailMultipliers(Integer otRuleDetailId);
	
	OtRuleMultiplierDetail saveOrUpdateOtRuleMultiplierDetail(OtRuleMultiplierDetail otRuleMultiplierDetail);

	Integer getRuleMultiplierIdBySortIndex(Integer ruleSortIndex);
	
	OtRuleMultiplier saveOrUpdateOtRuleMultiplier(OtRuleMultiplier otRuleMultiplier);
}
