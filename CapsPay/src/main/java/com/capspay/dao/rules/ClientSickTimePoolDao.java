package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientSickTimePoolComboDto;
import com.capspay.dto.rules.ClientSickTimePoolDto;
import com.capspay.model.rules.ClientSickTimePool;

public interface ClientSickTimePoolDao {

	List<ClientSickTimePoolDto> getClientSickTimePoolList(Integer eorId);

    ClientSickTimePool saveOrUpdateClientSickTimePool(ClientSickTimePool clientSickTimePool);

    List<ClientSickTimePoolComboDto> getClientSickTimePoolComboList(Integer eorId);

    List<ClientComboDto> getSubscribedClientList(Integer clientSickTimePoolId, Integer eorId) throws Exception;

    List<ClientComboDto> getUnSubscribedClientList(Integer clientSickTimePoolId, Integer eorId) throws Exception;

    void updatePoolSickTimeClient(String clientIds, Integer clientSickTimePoolId, Integer updateUser);

    void removeAllFromPoolSickTimeClient(Integer clientSickTimePoolId, Integer updateUser);
	
}