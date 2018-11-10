package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientSickTimePoolComboDto;
import com.capspay.dto.rules.ClientSickTimePoolDto;


public interface ClientSickTimePoolService {

	List<ClientSickTimePoolDto> getClientSickTimePoolList(Integer eorId);

	ClientSickTimePoolDto saveOrUpdateClientSickTimePool(ClientSickTimePoolDto clientSickTimePoolDto) throws Exception;

	List<ClientSickTimePoolComboDto> getClientSickTimePoolComboList(Integer eorId) throws Exception;

	List<ClientComboDto> getSubscribedClientList(Integer clientSickTimePoolId, Integer eorId) throws Exception;

	List<ClientComboDto> getUnSubscribedClientList(Integer clientSickTimePoolId, Integer eorId) throws Exception;

}