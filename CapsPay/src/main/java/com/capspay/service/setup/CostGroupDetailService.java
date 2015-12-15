package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.CostGroupDetailDto;
import com.capspay.dto.setup.CostGroupOverHeadDto;

/**
 * @author jgosala
 *
 */
public interface CostGroupDetailService {
	
	List<CostGroupDetailDto> getCostGroupCostCodeList(Integer eorId, Integer costGroupId, String tk1Value, Integer categoryTypeId);
	
	List<CostGroupOverHeadDto> getCostGroupOverHeadList(Integer costGroupId, Integer eorId, Integer categoryTypeId);
	
	CostGroupOverHeadDto saveOrUpdateCostGroupOverHead(CostGroupOverHeadDto costGroupOverHeadDto) throws Exception;
	
	CostGroupDetailDto saveOrUpdateCostGroupDetail(CostGroupDetailDto costGroupDetailDto) throws Exception;
}
