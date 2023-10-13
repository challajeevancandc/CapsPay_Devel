package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.setup.ClientNotAllowedTitlesDto;
import com.capspay.model.setup.ClientNotAllowedTitles;

public interface ClientNotAllowedTitlesDao {

	
	List<ClientNotAllowedTitlesDto> getClientNotAllowedTitlesList(ClientNotAllowedTitlesDto clientNotAllowedTitlesDto);
	
	ClientNotAllowedTitles saveOrUpdateClientNotAllowedTitles(ClientNotAllowedTitles clientNotAllowedTitles) ;
	
	List<ContractComboDto> getContractComboList(ClientNotAllowedTitlesDto clientNotAllowedTitlesDto) throws Exception;
	
	public <T>  T getEntityById(Class<T> entityName, final Integer id)throws Exception;
	
	
	
}
