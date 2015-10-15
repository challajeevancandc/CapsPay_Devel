package com.capspay.dao.rules;

import java.util.Date;
import java.util.List;

import com.capspay.dto.rules.OtRuleHeaderDetailDto;
import com.capspay.dto.rules.OtRuleHeaderDto;
import com.capspay.model.rules.OtRule;
import com.capspay.model.rules.OtRuleHeader;
import com.capspay.model.rules.OtRuleHeaderDetail;

public interface OtRuleDao {
	
	List<OtRule> getOTRuleList();
	List<Object> getOtRuleEffectiveDateList(Long otRuleId);
	List<OtRuleHeaderDetailDto> getOtHeaderDetails(Long otRuleHeaderId);
	OtRuleHeaderDto getOtHeader(Long otRuleId, Date effectiveDate);
	OtRule saveOrUpdateOtRule(OtRule otRule);
	OtRuleHeader saveOrUpdateOtRuleHeader(OtRuleHeader otRuleHeader);
	OtRuleHeaderDetail saveOrUpdateOtRuleHeaderDetail(
			OtRuleHeaderDetail otRuleHeaderDetail);
}
