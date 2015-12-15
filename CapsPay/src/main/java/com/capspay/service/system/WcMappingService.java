package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.WcMappingDto;

public interface WcMappingService {

	List<WcMappingDto> getAllWcMappingList(Integer workersCompensationId) throws Exception;

	WcMappingDto saveOrUpdateWcMapping(WcMappingDto wcMappingDto) throws Exception;
}
