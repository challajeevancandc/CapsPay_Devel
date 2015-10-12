package com.capspay.dao.rules;

import java.util.Date;
import java.util.List;

import com.capspay.dto.rules.OtRuleHeaderDto;
import com.capspay.model.rules.OtRule;

public interface OtRuleDao {
	
	List<OtRule> getOTRuleList();
	List<Object> getOtRuleEffectiveDateList(Long otRuleId);
	List<OtRuleHeaderDto> getOtHeaderDetailsList(Long otRuleId, Date effectiveDate);
}
