package com.capspay.service.client;
import java.util.List;

import com.capspay.dto.client.ClientBillingSuiDto;

public interface ClientBillingSuiService {
	
	List<Object[]> getClientBillingSuiYearComboList(Long eorId, String filterParam);
	
	List<ClientBillingSuiDto> getClientBillingSuiList(Long clientId,Long eorId, Integer year);
	
	ClientBillingSuiDto saveOrUpdateClientBillingSui(ClientBillingSuiDto clientBillingSuiDto);

}
