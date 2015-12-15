package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.AccruedFringeDto;

public interface AccruedFringeDao {

	public List<AccruedFringeDto> getAccruedFringeList(Integer eorId, Integer clientId, Integer fringeTypeId);
	
	public List<AccruedFringeDto> getPendingAccruedFringeList(Integer eorId, Integer clientId, Integer fringeTypeId);

}
