package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.AccruedFringeDto;

public interface AccruedFringeDao {

	public List<AccruedFringeDto> getAccruedFringeList(Long eorId, Long clientId, Long fringeTypeId);
	
	public List<AccruedFringeDto> getPendingAccruedFringeList(Long eorId, Long clientId, Long fringeTypeId);

}
