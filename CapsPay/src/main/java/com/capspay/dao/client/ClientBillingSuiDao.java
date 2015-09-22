package com.capspay.dao.client;

import java.util.List;

import com.capspay.model.client.ClientBillingSui;

public interface ClientBillingSuiDao {
	
	List<Object[]> getClientBillingSuiYearComboList(Long eorId, String filterParam);
	
	List<ClientBillingSui> getClientBillingSuiList(Long eorId, Long clientId, Integer year);
	
	ClientBillingSui saveOrUpdateClientBillingSui(ClientBillingSui clientBillingSui);

}
