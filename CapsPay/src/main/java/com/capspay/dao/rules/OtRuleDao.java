package com.capspay.dao.rules;

import java.util.Date;
import java.util.List;

import com.capspay.dto.rules.OtRuleHeaderDetailDto;
import com.capspay.dto.rules.OtRuleHeaderDto;
import com.capspay.model.rules.OtRule;

public interface OtRuleDao {
	
	List<OtRule> getOTRuleList();
	List<Object> getOtRuleEffectiveDateList(Long otRuleId);
	List<OtRuleHeaderDetailDto> getOtHeaderDetails(Long otRuleHeaderId);
	OtRuleHeaderDto getOtHeader(Long otRuleId, Date effectiveDate);
}
