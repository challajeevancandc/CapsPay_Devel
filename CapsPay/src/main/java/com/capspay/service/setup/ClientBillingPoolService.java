package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.ClientBillingPoolDto;

public interface ClientBillingPoolService {

	List<ClientBillingPoolDto> getClientBillingPoolList(Long eorId);

	ClientBillingPoolDto saveOrUpdateClientBillingPool(ClientBillingPoolDto clientBillingPoolDto);
}
