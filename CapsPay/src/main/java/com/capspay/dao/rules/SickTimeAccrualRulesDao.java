package com.capspay.dao.rules;

import java.util.List;

import com.capspay.model.rules.SickTimeAccrualRules;

public interface SickTimeAccrualRulesDao {

	List<SickTimeAccrualRules> getSickTimeAccrualRulesList();

	SickTimeAccrualRules saveOrUpdateSickTimeAccrualRules(SickTimeAccrualRules sickTimeAccrualRules);
}
