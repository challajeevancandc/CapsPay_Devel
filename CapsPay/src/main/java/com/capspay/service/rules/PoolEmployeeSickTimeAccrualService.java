package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.PoolEmployeeSickTimeAccrualDto;
import com.capspay.dto.rules.PoolSickTimeAccrualRulesDto;
import com.capspay.dto.rules.SickTimeAccrualRulesDto;

public interface PoolEmployeeSickTimeAccrualService {

	List<PoolEmployeeSickTimeAccrualDto> getPoolEmployeeSickTimeAccrualList(Integer sickTimeAccrualRuleId, Integer clientSickTimePoolId) throws Exception;

	List<SickTimeAccrualRulesDto> getRuleNameByPoolId(Integer clientSickTimePoolId) throws Exception;
	
	PoolEmployeeSickTimeAccrualDto saveOrUpdatePoolEmployeeSickTimeAccrual(PoolEmployeeSickTimeAccrualDto poolEmployeeSickTimeAccrualDto) throws Exception;
}
