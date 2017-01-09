package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.ClientSickTimeAccrualRulesDto;
import com.capspay.model.rules.ClientSickTimeAccrualRules;

public interface ClientSickTimeAccrualRulesDao {

	List<ClientSickTimeAccrualRulesDto> getClientSickTimeAccrualRulesList(Integer clientId);

	ClientSickTimeAccrualRules saveOrUpdateClientSickTimeAccrualRules(ClientSickTimeAccrualRules clientSickTimeAccrualRules);
}
