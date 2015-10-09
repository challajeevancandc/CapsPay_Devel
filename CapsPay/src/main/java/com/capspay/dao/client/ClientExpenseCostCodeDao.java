package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientExpenseCostCodeBudgetDto;
import com.capspay.dto.client.ClientExpenseCostCodeDto;
import com.capspay.model.client.ClientExpenseCostCode;

public interface ClientExpenseCostCodeDao {
	
	List<ClientExpenseCostCodeDto> getClientExpenseCostCodeList(Long clientId, Long contractId);
	
	ClientExpenseCostCode saveOrUpdateClientExpenseCostCode(ClientExpenseCostCode clientExpenseCostCode);
	
	List<ClientExpenseCostCodeBudgetDto> getClientExpenseCostCodeBudgeList();
	
	ClientExpenseCostCodeDto getClientExpenseCostCodeListById(Long clientExpenseCostCodeId);
	
}
