package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientExpenseCostCodeBudgetDto;
import com.capspay.dto.client.ClientExpenseCostCodeDto;

public interface ClientExpenseCostCodeService {
	
	List<ClientExpenseCostCodeDto> getClientExpenseCostCodeList(Long clientId, Long contractId) throws Exception;
	
	ClientExpenseCostCodeDto saveOrUpdateClientExpenseCostCodeDto(ClientExpenseCostCodeDto clientExpenseCostCodeDto) throws Exception;
	
	List<ClientExpenseCostCodeBudgetDto> getClientExpenseCostCodeBudgeList() throws Exception;

}
