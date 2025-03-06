package com.capspay.dao.setup;

import java.util.List;
import java.util.Map;

import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.setup.UnionDto;
import com.capspay.model.setup.Union;

public interface UnionDao {

	List<UnionDto> getUnionList();

	Union saveOrUpdateUnion(Union union);

	List<UnionComboDto> getUnionComboList(String filterParam);
	
	List<UnionComboDto> getUnionComboListForDeductions(String unionId);

	List<UnionComboDto> getUnionComboListByContractType(String contractType);

	Integer checkUnionIsInUseOrNot(Integer unionLocalId);
	
	List<UnionComboDto> getUnionLocalComboListForTimecard(Integer clientId, Integer projectId, Integer locationId, String contractType, Integer isHRCSchedules);

	List<UnionComboDto> getUnionLocalComboListByParams(Integer clientId, Integer projectId, Integer locationId, String contractType, Integer isHRCSchedules);

	List<Map<String, Object>> getAllUnionsByParams(String filter, Integer rowCount, Integer startIndex) throws Exception;

	String getUnionIdByUnionLocalId(Integer unionLocationId);

}
