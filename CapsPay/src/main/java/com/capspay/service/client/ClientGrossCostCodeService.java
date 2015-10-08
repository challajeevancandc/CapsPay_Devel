package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientGrossCostCodeDto;

public interface ClientGrossCostCodeService {
	
	List<ClientGrossCostCodeDto> getClientGrossCostCodeList(Long clientId);
	
	ClientGrossCostCodeDto saveOrUpdateClientGrossCostCode(ClientGrossCostCodeDto clientGrossCostCodeDto);

}
