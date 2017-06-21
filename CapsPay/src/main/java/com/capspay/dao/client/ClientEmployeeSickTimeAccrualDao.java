package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientEmployeeSickTimeAccrualDto;
import com.capspay.model.client.ClientEmployeeSickTimeAccrual;

public interface ClientEmployeeSickTimeAccrualDao {
	
	List<ClientEmployeeSickTimeAccrualDto> getClientEmployeeSickTimeAccrualList(final Integer clientId);

	ClientEmployeeSickTimeAccrual saveOrUpdateClientEmployeeSickTimeAccrual(ClientEmployeeSickTimeAccrual clientEmployeeSickTimeAccrual);
}
