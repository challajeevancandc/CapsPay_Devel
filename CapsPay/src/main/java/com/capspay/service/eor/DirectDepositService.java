package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.DirectDepositDto;

public interface DirectDepositService {
	
	public List<DirectDepositDto> getDirectDepositList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit) throws Exception;
	
}
