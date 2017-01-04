package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.DirectDepositDto;

public interface DirectDepositDao {

	public List<DirectDepositDto> getDirectDepositList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit);
	
}