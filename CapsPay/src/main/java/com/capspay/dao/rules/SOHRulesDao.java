package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.SOHRulesHeaderDto;
import com.capspay.dto.rules.SOHRulesDto;
import com.capspay.model.rules.SOHRule;
import com.capspay.model.rules.SOHRulesHeader;

public interface SOHRulesDao {

	List<SOHRulesDto> getSOHRuleList();
	
	SOHRule saveOrUpdateSOHRules(SOHRule sohRule);
	
	List<RulesEffectiveDateComboDto> getSOHRuleEfectiveDateList(Integer sohRuleId);
	
	List<SOHRulesHeaderDto> getSOHRuleHeaderList(Integer sohRuleId, String effectiveDate);
	
	SOHRulesHeader saveOrUpdateSOHRulesHeader(SOHRulesHeader sohRulesHeader);

	void deleteSOHRulesHeader(Integer sohRuleId, Integer updateUser);
	
	List<SOHRulesDto> getSOHRulesComboList();
	
	String checkSOHInUse(Integer sohRuleId);
	
	String checkDuplicateSOH(Integer sohRuleId, Long locationId);

	String checkLocationExistInStateMinWage(String locationCode);
}