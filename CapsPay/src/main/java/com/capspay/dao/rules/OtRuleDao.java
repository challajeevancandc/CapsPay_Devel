package com.capspay.dao.rules;

import java.util.List;

import com.capspay.model.rules.OtRule;

public interface OtRuleDao {
	List<OtRule> getOTRuleList();
	List<Object> getOtRuleEffectiveDateList(Long otRuleId);
}
