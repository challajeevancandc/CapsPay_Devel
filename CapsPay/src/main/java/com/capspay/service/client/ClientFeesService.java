package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientFeesDto;

public interface ClientFeesService {
	
	List<ClientFeesDto> getClientFeesList(Integer clientId) throws Exception;
	
	ClientFeesDto saveOrUpdateClientFees(ClientFeesDto clientFeesDto) throws Exception;

    ClientFeesDto getClientFeeByClientIdAndFeeTypeId(Integer clientId, Integer feeType) throws Exception;

}
