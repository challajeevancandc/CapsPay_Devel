package com.capspay.dao.client;

import java.util.Date;
import java.util.List;

import com.capspay.dto.client.ClientFeesDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.model.client.ClientFees;

public interface ClientFeesDao {
	
	List<ClientFeesDto> getClientFeesList(Integer clientId);
	
	ClientFees saveOrUpdateClientFees(ClientFees clientFees); 
	ClientFeesDto getclientDetails(Integer feeTypeId, Date effectiveDate, Integer clientId);
	List<RulesEffectiveDateComboDto> getClientEffectiveDateList(Integer feeTypeId, Integer clientId);
    ClientFeesDto getclientExistingEffectiveDate(Integer feeTypeId, String effectiveDate);
    void updateExistingExpDate(Integer feeTypeId, String effectiveDate, String expiryDate);

}
