package com.capspay.dao.rules;

import java.util.List;

import com.capspay.model.rules.FringeRule;


public interface FringeRuleDao {

	List<FringeRule> getFringeRuleList();

	FringeRule saveOrUpdateFringeRule(FringeRule fringeRule);
	
	List<FringeRule> getFringeRuleComboList();
}
