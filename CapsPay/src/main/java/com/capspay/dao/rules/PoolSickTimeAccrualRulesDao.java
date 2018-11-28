package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.PoolSickTimeAccrualRulesDto;
import com.capspay.model.rules.PoolSickTimeAccrualRules;

public interface PoolSickTimeAccrualRulesDao {

	List<PoolSickTimeAccrualRulesDto> getPoolSickTimeAccrualRulesList(Integer eorId);

	PoolSickTimeAccrualRules saveOrUpdatePoolSickTimeAccrualRules(PoolSickTimeAccrualRules poolSickTimeAccrualRules);
}
