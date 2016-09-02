package com.capspay.service.client;
import java.util.List;

import com.capspay.dto.client.ClientBillingSuiDto;

public interface ClientBillingSuiService {
	
	List<Object[]> getClientBillingSuiYearComboList(Integer eorId, String filterParam) throws Exception;
	
	List<ClientBillingSuiDto> getClientBillingSuiList(Integer clientId,Integer eorId, Integer year) throws Exception;
	
	ClientBillingSuiDto saveOrUpdateClientBillingSui(ClientBillingSuiDto clientBillingSuiDto) throws Exception;
	
	void saveImportedClientBillingSuiList(List<ClientBillingSuiDto> clientBillingSuiList);

}
