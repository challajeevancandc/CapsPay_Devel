package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientBankingInformationDto;

public interface ClientBankingInformationService {

	List<ClientBankingInformationDto> getClientBankingInformationList(Integer clientId) throws Exception;

	ClientBankingInformationDto saveOrUpdateClientBankingInformation(ClientBankingInformationDto clientBankingInformationDto) throws Exception;
	
	public Integer clientACHDebitUpdate(Integer clientId, Integer isACHDebitConsolidateToOneTransaction, Integer isACHDebitSpecialRequirements, String achDebitNotes);
}
