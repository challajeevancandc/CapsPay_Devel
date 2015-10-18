package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.OtLongDayRuleComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.OtLongDayRuleDetailDto;
import com.capspay.dto.rules.OtLongDayRuleDto;


public interface OTLongDayRuleService {

	List<OtLongDayRuleComboDto> getOTLongDayRuleComboList() throws Exception;
	
	List<RulesEffectiveDateComboDto> getOtLongDayRuleEfectiveDateList(Long otLongDayRuleId) throws Exception;
	
	List<OtLongDayRuleDto> getOTLongDayRuleList() throws Exception;
	
	OtLongDayRuleDto saveOrUpdateOtLongDayRuleDto(OtLongDayRuleDto otLongDayRuleDto) throws Exception;
	
	List<OtLongDayRuleDetailDto> getOTLongDayRuleDetailList(String effectiveDate, Long otLongDayRuleId) throws Exception;
	
}
