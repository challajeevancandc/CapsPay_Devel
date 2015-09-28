package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientDto;

public interface ClientService {

	List<ClientComboDto> getClientComboList(Long eorId, String searchParam);

	List<ClientDto> getClientLists(Long eorId, String filterParam, String sortOrder, int offset);
	
	List<Object[]> getCurrentClientDetailByClientId(final Long clientId);
	
}
