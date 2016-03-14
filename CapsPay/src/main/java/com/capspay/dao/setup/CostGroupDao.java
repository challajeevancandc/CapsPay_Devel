package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.CostGroupComboDto;
import com.capspay.dto.setup.CostGroupDto;
import com.capspay.model.setup.CostGroup;

public interface CostGroupDao {

	List<CostGroupDto> getCostGroupList(Integer eorId, Integer page, Integer startIndex, Integer pageSize,  String sortParams, String filterParams);

	Integer getTotalCostGroup(Integer eorId, String filterParams);

	CostGroup saveOrUpdateCostGroup(CostGroup costGroup);

	List<CostGroupComboDto> getCostGroupComboList(Integer eorId, String costGroup, Integer costGroupId);

	void copyCostGroup(Integer oldCostCodeGroupId, Integer costCodeGroupId, Integer updateUser);
}
