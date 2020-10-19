package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.SOHRulesHeaderDto;
import com.capspay.dto.rules.SOHRulesDto;

public interface SOHRulesService {

	List<SOHRulesDto> getSOHRuleList() throws Exception;
	
	SOHRulesDto saveOrUpdateSOHRules(SOHRulesDto sohRulesDto) throws Exception;

	List<RulesEffectiveDateComboDto> getSOHRuleEfectiveDateList(Integer sohRuleId) throws Exception;
	
	List<SOHRulesHeaderDto> getSOHRuleHeaderList(Integer sohRuleId, String effectiveDate) throws Exception;

	List<SOHRulesDto> getSOHRulesComboList() throws Exception;
	
	String checkSOHInUse(Integer sohRuleId) throws Exception;
	
	String checkDuplicateSOH(Integer sohRuleId, Long locationId) throws Exception;

	String checkLocationExistInStateMinWage(String locationCode) throws Exception;
}