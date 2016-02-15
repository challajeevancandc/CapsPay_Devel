package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.AccruedFringeDto;

public interface AccruedFringeService {
	
	public List<AccruedFringeDto> getAccruedFringeList(Integer eorId, Integer clientId,  Integer showAllClients,  Integer fringeTypeId,  Integer showPendingBatches, String filter, String sortColumn, String sortDirection, Integer pageOffset, Integer pageLimit) throws Exception;
	
}
