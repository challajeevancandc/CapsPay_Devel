package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientEmployeeSickTimeAccrualDto;

public interface ClientEmployeeSickTimeAccrualService {

	List<ClientEmployeeSickTimeAccrualDto> getClientEmployeeSickTimeAccrualList(final Integer clientId) throws Exception;

	ClientEmployeeSickTimeAccrualDto saveOrUpdateClientEmployeeSickTimeAccrual(ClientEmployeeSickTimeAccrualDto clientEmployeeSickTimeAccrualDto) throws Exception;
}
