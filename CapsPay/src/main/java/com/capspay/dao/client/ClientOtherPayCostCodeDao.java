package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientOtherPayCostCodeDto;
import com.capspay.model.client.ClientOtherPayCostCode;

public interface ClientOtherPayCostCodeDao {
	
	List<ClientOtherPayCostCodeDto> getClientOtherPayCostCodeList(Integer clientId, Integer contractId);
	
	ClientOtherPayCostCode saveOrUpdateClientExpenseCostCode(ClientOtherPayCostCode clientOtherPayCostCode);
	
	ClientOtherPayCostCodeDto getClientOtherPayCostCodeListById(Integer clientOtherPayCostCodeId);

}
