package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientBankingInformationDto;
import com.capspay.model.client.ClientBankingInformation;

public interface ClientBankingInformationDao {

	List<ClientBankingInformationDto> getClientBankingInformationList(Integer clientId);
	
	ClientBankingInformation saveOrUpdateClientBankingInformation(ClientBankingInformation clientBankingInformation);
	
	Integer clientACHDebitUpdate(Integer clientId, Integer isACHDebitConsolidateToOneTransaction, Integer isACHDebitSpecialRequirements, String achDebitNotes);
}
