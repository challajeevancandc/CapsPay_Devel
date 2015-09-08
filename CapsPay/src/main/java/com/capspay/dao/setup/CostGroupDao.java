package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.CostGroup;

public interface CostGroupDao {

	List<CostGroup> getCostGroupList(Long eorId);

	CostGroup saveOrUpdateCostGroup(CostGroup costGroup);

	List<Object[]> getCostGroupComboList(Long eorId, String filterParam);
}
