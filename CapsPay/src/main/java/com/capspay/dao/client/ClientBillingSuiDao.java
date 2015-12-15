package com.capspay.dao.client;

import java.util.List;

import com.capspay.model.client.ClientBillingSui;

public interface ClientBillingSuiDao {
	
	List<Object[]> getClientBillingSuiYearComboList(Integer eorId, String filterParam);
	
	List<ClientBillingSui> getClientBillingSuiList(Integer eorId, Integer clientId, Integer year);
	
	ClientBillingSui saveOrUpdateClientBillingSui(ClientBillingSui clientBillingSui);

}
