package com.capspay.service.setup;

import com.capspay.dto.setup.OfficeBankMappingDto;

public interface OfficeBankMappingService {
	
	OfficeBankMappingDto saveOrUpdateOfficeBankMapping(OfficeBankMappingDto officeBankMappingDto) throws Exception;

}
