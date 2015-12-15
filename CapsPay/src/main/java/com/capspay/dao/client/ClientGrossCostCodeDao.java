package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientGrossCostCodeDto;
import com.capspay.model.client.ClientGrossCostCode;

public interface ClientGrossCostCodeDao {
	
	List<ClientGrossCostCodeDto> getClientGrossCostCodeList(Integer clientId);
	
	ClientGrossCostCode saveOrUpdateClientGrossCostCode(ClientGrossCostCode clientGrossCostCode);
	
	ClientGrossCostCodeDto getClientGrossCostCodeListById(Integer clientGrossCostCodeId);

}
