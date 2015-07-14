package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.CostGroupDto;

public interface CostGroupService {

	List<CostGroupDto> getCostGroupList(Long ideor);

	CostGroupDto saveOrUpdateCostGroup(CostGroupDto costGroupDto);
}
