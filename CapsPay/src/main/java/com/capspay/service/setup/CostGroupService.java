package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.CostGroupComboDto;
import com.capspay.dto.setup.CostGroupDto;

public interface CostGroupService {

	List<CostGroupDto> getCostGroupList(Integer eorId, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) throws Exception;

	Integer getTotalCostGroup(Integer eorId, String filter) throws Exception;

	CostGroupDto saveOrUpdateCostGroup(CostGroupDto costGroupDto) throws Exception;

	List<CostGroupComboDto> getCostGroupComboList(Integer eorId, String costGroup, Integer costGroupId) throws Exception;

}
