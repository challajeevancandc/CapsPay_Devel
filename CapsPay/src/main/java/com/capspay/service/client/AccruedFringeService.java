package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.AccruedFringeDto;

public interface AccruedFringeService {
	
	public List<AccruedFringeDto> getAccruedFringeList(Long eorId, Long clientId, Long fringeTypeId, Integer isPending) throws Exception;
	
}
