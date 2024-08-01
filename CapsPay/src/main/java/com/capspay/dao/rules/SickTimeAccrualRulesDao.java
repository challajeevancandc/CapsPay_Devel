package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.SickTimeAccrualRulesDto;
import com.capspay.model.rules.SickTimeAccrualRules;

public interface SickTimeAccrualRulesDao {

	List<SickTimeAccrualRules> getSickTimeAccrualRulesList();

	SickTimeAccrualRules saveOrUpdateSickTimeAccrualRules(SickTimeAccrualRules sickTimeAccrualRules);
	
	List<SickTimeAccrualRulesDto> getSickTimeAccrualRulesComboList();

	Integer isRuleInUse(Integer sickTimeAccrualRuleId);

	Integer isRuleNameChanged(Integer sickTimeAccrualRuleId,String ruleName);
}
