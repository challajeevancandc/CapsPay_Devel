package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientBillingSuiDto;
import com.capspay.dto.combo.YearDto;
import com.capspay.model.client.ClientBillingSui;

public interface ClientBillingSuiDao {
	
	List<YearDto> getClientBillingSuiYearComboList(Integer eorId, String filterParam);
	
	List<ClientBillingSuiDto> getClientBillingSuiList(Integer eorId, Integer clientId, Integer year);
	
	ClientBillingSui saveOrUpdateClientBillingSui(ClientBillingSui clientBillingSui);
	
	Integer getExistingBillingSuiId(Integer clientId, Integer year, String state, String effectiveDate);

}
