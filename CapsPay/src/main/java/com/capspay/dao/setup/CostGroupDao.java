package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.CostGroup;

public interface CostGroupDao {

	List<CostGroup> getCostGroupList(Long ideor);

	CostGroup saveOrUpdateCostGroup(CostGroup costGroup);

	List<Object[]> getCostGroupComboList(Long ideor, String filterParam);
}
