package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientFeesDto;

public interface ClientFeesService {
	
	List<ClientFeesDto> getClientFeesList(Long clientId);
	
	ClientFeesDto saveOrUpdateClientFees(ClientFeesDto clientFeesDto); 

}
