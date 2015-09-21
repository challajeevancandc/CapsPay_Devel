package com.capspay.service.client;
import java.util.List;

import com.capspay.dto.client.ClientBillingSuiDto;

public interface ClientBillingSuiService {
	
	List<Integer> getYearComboList(Long eorId, String filterParam);
	
	List<ClientBillingSuiDto> getClientBillingSuiList(Long clientId,Long eorId, Integer year);
	
	ClientBillingSuiDto saveOrUpdateClientBillingSui(ClientBillingSuiDto clientBillingSuiDto);

}
