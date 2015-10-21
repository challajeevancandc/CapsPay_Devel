package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.CostGroupComboDto;
import com.capspay.dto.setup.CostGroupDto;

public interface CostGroupService {

	List<CostGroupDto> getCostGroupList(Long eorId) throws Exception;

	CostGroupDto saveOrUpdateCostGroup(CostGroupDto costGroupDto)throws Exception;

	List<CostGroupComboDto> getCostGroupComboList(Long eorId, String costGroup, Long costGroupId) throws Exception;

}
