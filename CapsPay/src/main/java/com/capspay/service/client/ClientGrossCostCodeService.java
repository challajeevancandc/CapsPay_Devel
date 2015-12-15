package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientGrossCostCodeDto;

public interface ClientGrossCostCodeService {
	
	List<ClientGrossCostCodeDto> getClientGrossCostCodeList(Integer clientId) throws Exception;
	
	ClientGrossCostCodeDto saveOrUpdateClientGrossCostCode(ClientGrossCostCodeDto clientGrossCostCodeDto) throws Exception;

}
