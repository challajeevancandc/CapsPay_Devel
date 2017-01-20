package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.DirectDepositAutomationDto;

public interface DirectDepositAutomationService {
	
	public List<DirectDepositAutomationDto> getDirectDepositAutomationList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit, String filter, Integer eorId) throws Exception;
	
	public DirectDepositAutomationDto generateDDFile(List<DirectDepositAutomationDto> directDepositData) throws Exception;
	
	public void updateChecksAsSentToBank(String checkNumbersSentToBank) throws Exception;
}
