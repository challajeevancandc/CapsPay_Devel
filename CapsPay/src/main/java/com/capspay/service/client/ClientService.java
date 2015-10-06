package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.combo.ClientDto;
import com.capspay.dto.combo.ClientHeaderComboDto;

public interface ClientService {

	List<ClientHeaderComboDto> getClientHeaderComboList(Long eorId, Long clientId, String clientName);

	List<ClientDto> getClientLists(Long eorId, String filterParam, String sortOrder, int offset);
	
	List<Object[]> getCurrentClientDetailByClientId(final Long clientId);
	
}
