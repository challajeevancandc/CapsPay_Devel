package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.DirectDepositAutomationDto;
import com.capspay.dto.eor.PaymentRecordUpdateDto;

public interface DirectDepositAutomationDao {

	public List<DirectDepositAutomationDto> getDirectDepositAutomationList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit, String filterParams, Integer eorId);
	
	public void updateChecksAsSentToBank(List<PaymentRecordUpdateDto> checkNumbers);
	
	public void updateBatchNumberForBank(int batchNumber, int bankId) throws Exception;
	
	public int getLatestBatchNumber();
	
	public int checkDDGeneratedOrNot(String checkNumbers, String psPaymentIds);
}