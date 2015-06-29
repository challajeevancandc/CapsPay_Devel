package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.CostGroupDto;

/**
 * Service layer to access the all setup CostGroup list 
 * @author svangara
 *
 */

public interface CostGroupService {

	List<CostGroupDto> getCostGroupList(Long ideor);
	CostGroupDto saveOrUpdateCostGroup(CostGroupDto costGroupDto);
}
