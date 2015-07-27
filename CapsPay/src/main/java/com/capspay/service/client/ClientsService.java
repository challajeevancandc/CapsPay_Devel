package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.combo.ClientsComboDto;

public interface ClientsService {

	List<ClientsComboDto> getClientsComboList(Long ideor);
}
