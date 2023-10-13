package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.setup.ClientNotAllowedTitlesDto;

public interface ClientNotAllowedTitlesService {
	
	List<ClientNotAllowedTitlesDto> getClientNotAllowedTitlesList(ClientNotAllowedTitlesDto clientNotAllowedTitlesDto) throws Exception;
	
	ClientNotAllowedTitlesDto saveOrUpdateClientNotAllowedTitles(ClientNotAllowedTitlesDto clientNotAllowedTitlesDto) throws Exception;
	
    List<ContractComboDto> getContractComboList(ClientNotAllowedTitlesDto clientNotAllowedTitlesDto) throws Exception;
}
