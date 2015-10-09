package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientOtherPayCostCodeDto;
import com.capspay.model.client.ClientOtherPayCostCode;

/**
 * @author apuppala
 *
 */
public interface ClientOtherPayCostCodeDao {
	
	List<ClientOtherPayCostCodeDto> getClientOtherPayCostCodeList(Long clientId, Long contractId);
	
	ClientOtherPayCostCode saveOrUpdateClientExpenseCostCode(ClientOtherPayCostCode clientOtherPayCostCode);
	
	ClientOtherPayCostCodeDto getClientOtherPayCostCodeListById(Long clientOtherPayCostCodeId);

}
