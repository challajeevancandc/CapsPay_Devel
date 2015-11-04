package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.CostGroupComboDto;
import com.capspay.dto.setup.CostGroupDto;
import com.capspay.model.setup.CostGroup;

public interface CostGroupDao {

	List<CostGroupDto> getCostGroupList(Long eorId, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection,String filter);

	Long getTotalCostGroup(Long eorId);
	
	CostGroup saveOrUpdateCostGroup(CostGroup costGroup);

	List<CostGroupComboDto> getCostGroupComboList(Long eorId, String costGroup, Long costGroupId);
	
	void copyCostGroup(Long oldCostCodeGroupId, Long costCodeGroupId, Long updateUser);
}
