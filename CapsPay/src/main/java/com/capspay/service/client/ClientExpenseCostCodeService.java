package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientExpenseCostCodeDto;

public interface ClientExpenseCostCodeService {
	
	List<ClientExpenseCostCodeDto> getClientExpenseCostCodeList(Integer clientId, Integer contractId) throws Exception;
	
	ClientExpenseCostCodeDto saveOrUpdateClientExpenseCostCodeDto(ClientExpenseCostCodeDto clientExpenseCostCodeDto) throws Exception;
	
}
