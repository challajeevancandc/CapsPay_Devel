package com.capspay.dao.rules;

import java.util.List;

import com.capspay.model.rules.MPRules;

public interface MPRulesDao {

	List<MPRules> getMPRulesComboList();

	List<MPRules> getMPRulesList();

	List<Object> getMPRulesEffectiveDateList(Long mpRuleId);
}
