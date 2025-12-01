package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientFeesDto;
import com.capspay.model.client.ClientFees;

public interface ClientFeesDao {
	
	List<ClientFeesDto> getClientFeesList(Integer clientId);
	
	ClientFees saveOrUpdateClientFees(ClientFees clientFees);

    ClientFeesDto getClientFeeByClientIdAndFeeType(Integer clientId, Integer feeTypeId);

}
