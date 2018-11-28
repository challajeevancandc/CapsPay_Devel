<<<<<<< HEAD
package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.PoolSickTimeAccrualRulesDto;

public interface PoolSickTimeAccrualRulesService {

	List<PoolSickTimeAccrualRulesDto> getPoolSickTimeAccrualRulesList(Integer eorId) throws Exception;

	PoolSickTimeAccrualRulesDto saveOrUpdatePoolSickTimeAccrualRules(PoolSickTimeAccrualRulesDto poolSickTimeAccrualRulesDto) throws Exception;
}
||||||| merged common ancestors
=======
package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.PoolSickTimeAccrualRulesDto;

public interface PoolSickTimeAccrualRulesService {

	List<PoolSickTimeAccrualRulesDto> getPoolSickTimeAccrualRulesList() throws Exception;

	PoolSickTimeAccrualRulesDto saveOrUpdatePoolSickTimeAccrualRules(PoolSickTimeAccrualRulesDto poolSickTimeAccrualRulesDto) throws Exception;
}
>>>>>>> dbcc228aa0f9476b480b6d40958dfd3f5541773e
