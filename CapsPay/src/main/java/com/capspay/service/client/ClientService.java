package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientDto;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientHeaderComboDto;

public interface ClientService {

	List<ClientHeaderComboDto> getClientHeaderComboList(Long eorId, Long clientId, String clientName) throws Exception;

	List<ClientHeaderComboDto> getCurrentClientDetailByClientId(Long clientId)  throws Exception;
	
	ClientDto saveOrUpdateClient(ClientDto clientDto) throws Exception;

	List<ClientDto> getClientLists(Long eorId, Integer page,Integer startIndex, Integer pageSize, String sortColumn,String sortOrder, String filterParam) throws Exception;
	
	Long getTotalClients(Long eorId, String filterParam) throws Exception;
	
	List<ClientComboDto> getClientItemSelectorList(Long eorId) throws Exception;
	
	List<ClientComboDto> getBillingPoolClientItemSelectorList(Long eorId, Long clientBillingPoolId) throws Exception;
}
