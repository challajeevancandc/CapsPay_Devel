package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientCoordinatorsDto;

public interface ClientCoordinatorsService {

	List<ClientCoordinatorsDto> getClientCoordinatorsList(final Long clientId);

	ClientCoordinatorsDto saveOrUpdateClientCoordinators(ClientCoordinatorsDto ClientCoordinatorsDto);
}
