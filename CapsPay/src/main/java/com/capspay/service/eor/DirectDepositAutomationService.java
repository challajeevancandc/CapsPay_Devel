package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.DirectDepositAutomationDto;
import com.capspay.dto.eor.PaymentRecordUpdateDto;

public interface DirectDepositAutomationService {
	
	public List<DirectDepositAutomationDto> getDirectDepositAutomationList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit, String filter, Integer eorId) throws Exception;
	
	public DirectDepositAutomationDto generateDDFile(List<DirectDepositAutomationDto> directDepositData) throws Exception;
	
	public void updateChecksAsSentToBank(List<PaymentRecordUpdateDto> checkNumbers) throws Exception;
	
	public void updateBatchNumberForBank(int batchNumber, int bankId) throws Exception;
	
	public int getLatestBatchNumber() throws Exception;
}
