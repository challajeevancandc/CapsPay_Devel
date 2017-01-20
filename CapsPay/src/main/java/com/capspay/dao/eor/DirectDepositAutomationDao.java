package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.DirectDepositAutomationDto;

public interface DirectDepositAutomationDao {

	public List<DirectDepositAutomationDto> getDirectDepositAutomationList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit, String filterParams, Integer eorId);
	
	public void updateChecksAsSentToBank(String checkNumbersSentToBank);
	
}