package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.AccruedFringeDto;

public interface AccruedFringeDao {

	public List<AccruedFringeDto> getAccruedFringeList(Integer eorId, Integer clientId,  Integer showAllClients,  Integer fringeTypeId,  Integer showPendingBatches, String filter, String sortColumn, String sortDirection, Integer pageOffset, Integer pageLimit);
}
