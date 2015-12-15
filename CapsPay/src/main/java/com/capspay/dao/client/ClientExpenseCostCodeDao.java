package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientExpenseCostCodeDto;
import com.capspay.model.client.ClientExpenseCostCode;

public interface ClientExpenseCostCodeDao {
	
	List<ClientExpenseCostCodeDto> getClientExpenseCostCodeList(Integer clientId, Integer contractId);
	
	ClientExpenseCostCode saveOrUpdateClientExpenseCostCode(ClientExpenseCostCode clientExpenseCostCode);
		
	ClientExpenseCostCodeDto getClientExpenseCostCodeListById(Integer clientExpenseCostCodeId);
	
}
