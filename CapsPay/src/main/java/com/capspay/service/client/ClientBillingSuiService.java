package com.capspay.service.client;
import java.util.List;

import com.capspay.dto.client.ClientBillingSuiDto;
import com.capspay.dto.combo.YearDto;

public interface ClientBillingSuiService {
	
	List<YearDto> getClientBillingSuiYearComboList(Integer eorId, String filterParam) throws Exception;
	
	List<ClientBillingSuiDto> getClientBillingSuiList(Integer clientId,Integer eorId, Integer year) throws Exception;
	
	ClientBillingSuiDto saveOrUpdateClientBillingSui(ClientBillingSuiDto clientBillingSuiDto) throws Exception;
	
	void saveImportedClientBillingSuiList(List<ClientBillingSuiDto> clientBillingSuiList);

}
