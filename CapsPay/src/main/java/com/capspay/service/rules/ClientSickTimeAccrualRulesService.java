package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.ClientSickTimeAccrualRulesDto;

public interface ClientSickTimeAccrualRulesService {

	List<ClientSickTimeAccrualRulesDto> getClientSickTimeAccrualRulesList(Integer clientId) throws Exception;

	ClientSickTimeAccrualRulesDto saveOrUpdateClientSickTimeAccrualRules(ClientSickTimeAccrualRulesDto clientSickTimeAccrualRulesDto) throws Exception;
}
