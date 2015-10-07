package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientOtherPayCostCodeDto;

public interface ClientOtherPayCostCodeService {
	
	List<ClientOtherPayCostCodeDto> getClientOtherPayCostCodeList(Long clientId, Long contractId);
	
	ClientOtherPayCostCodeDto saveOrUpdateClientExpenseCostCode(ClientOtherPayCostCodeDto clientOtherPayCostCodeDto);

}
