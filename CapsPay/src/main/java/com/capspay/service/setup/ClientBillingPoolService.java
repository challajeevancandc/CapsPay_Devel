package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.ClientBillingPoolComboDto;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.setup.ClientBillingPoolDto;

public interface ClientBillingPoolService {

	List<ClientBillingPoolDto> getClientBillingPoolList(Integer eorId);

	ClientBillingPoolDto saveOrUpdateClientBillingPool(ClientBillingPoolDto clientBillingPoolDto) throws Exception;

	List<ClientBillingPoolComboDto> getClientBillingPoolComboList(Integer eorId) throws Exception;

	List<ClientComboDto> getSubscribedClientList(Integer clientBillingPoolId, Integer eorId) throws Exception;

	List<ClientComboDto> getUnSubscribedClientList(Integer clientBillingPoolId, Integer eorId) throws Exception;
}
