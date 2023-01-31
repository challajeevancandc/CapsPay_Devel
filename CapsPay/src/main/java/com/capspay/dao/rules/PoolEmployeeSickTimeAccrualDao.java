package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.PoolEmployeeSickTimeAccrualDto;
import com.capspay.dto.rules.SickTimeAccrualRulesDto;
import com.capspay.model.rules.PoolEmployeeSickTimeAccrual;
import com.capspay.model.rules.PoolSickTimeAccrualRules;

public interface PoolEmployeeSickTimeAccrualDao {

	List<PoolEmployeeSickTimeAccrualDto> getPoolEmployeeSickTimeAccrualList(Integer sickTimeAccrualRuleId, Integer clientSickTimePoolId);

	List<SickTimeAccrualRulesDto> getRuleNameByPoolId(Integer clientSickTimePoolId) throws Exception;
	
	PoolEmployeeSickTimeAccrual saveOrUpdatePoolEmployeeSickTimeAccrual(PoolEmployeeSickTimeAccrual poolEmployeeSickTimeAccrual);
}
