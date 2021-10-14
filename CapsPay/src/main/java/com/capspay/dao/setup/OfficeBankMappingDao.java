package com.capspay.dao.setup;

import com.capspay.dto.setup.OfficeBankMappingDto;
import com.capspay.model.setup.OfficeBankMapping;

public interface OfficeBankMappingDao {

	OfficeBankMapping saveOrUpdateOfficeBankMapping(OfficeBankMapping officeBankMapping);

	//OfficeBankMappingDto getOfficeBankMappingDto(Integer eorId, Integer officeId, Integer bankId) throws Exception;

	OfficeBankMapping getOfficeBankMapping(Integer eorId, Integer officeId, Integer bankId) throws Exception;
	
}
