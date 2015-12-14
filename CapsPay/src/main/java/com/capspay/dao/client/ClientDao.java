package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientDto;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.model.client.Client;

public interface ClientDao {
	
	List<ClientHeaderComboDto> getClientHeaderComboList(Long eorId, Long clientId, String clientName);

	List<ClientHeaderComboDto> getCurrentClientDetailByClientId(final Long clientId);
	
	Client saveOrUpdateClient(Client client);

	List<ClientDto> getClientList(Long eorId, Integer page, Integer startIndex,Integer pageSize, String sortParams, String filterParams);
	
	Long getTotalClients(Long eorId, String filterParams);
	
	List<ClientComboDto> getClientItemSelectorList(Long eorId);
	
	List<ClientComboDto> getBillingPoolClientItemSelectorList(Long eorId, Long clientBillingPoolId);
}
