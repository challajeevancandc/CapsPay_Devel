package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.combo.LookupComboDto;
import com.capspay.dto.system.LookupDto;

public interface LookupService {

	List<LookupDto> getAllLookupDetails() throws Exception;

	LookupDto addLookupForm(LookupDto lookupDto) throws Exception;

	List<LookupComboDto> getLookupComboList(String lookupName) throws Exception;
	
	List<LookupComboDto> getLookUpTableForProject(Integer clientId, Integer eorId, Integer contractTypeId);

	List<LookupComboDto> getProjectSpecialRuleList(Integer clientId,Integer projectId) throws Exception;
}
