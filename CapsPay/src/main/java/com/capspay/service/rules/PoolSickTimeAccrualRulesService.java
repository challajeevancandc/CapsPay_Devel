package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.PoolSickTimeAccrualRulesDto;

public interface PoolSickTimeAccrualRulesService {

	List<PoolSickTimeAccrualRulesDto> getPoolSickTimeAccrualRulesList(Integer eorId) throws Exception;

	PoolSickTimeAccrualRulesDto saveOrUpdatePoolSickTimeAccrualRules(PoolSickTimeAccrualRulesDto poolSickTimeAccrualRulesDto) throws Exception;
}
