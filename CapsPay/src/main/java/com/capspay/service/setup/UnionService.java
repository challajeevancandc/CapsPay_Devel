package com.capspay.service.setup;

import java.util.List;
import java.util.Map;

import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.setup.UnionDto;

public interface UnionService {

	List<UnionDto> getUnionList() throws Exception;

	UnionDto saveOrUpdateUnion(UnionDto unionDto) throws Exception;

	List<UnionComboDto> getUnionComboList(String filterParam) throws Exception;
	
	List<UnionComboDto> getUnionComboListForDeductions(String unionId) throws Exception;
	
	List<UnionComboDto> getUnionComboListByContractType(String contractType) throws Exception;
	
	List<UnionComboDto> getUnionLocalComboListForTimecard(Integer clientId, Integer projectId, Integer locationId, String contractType, Integer isHRCSchedules) throws Exception;

	List<Map<String, Object>> getAllUnionsByParams(String filter, Integer rowCount, Integer startIndex) throws Exception;
}
