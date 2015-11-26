package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.CostGroupDetailDto;
import com.capspay.dto.setup.CostGroupOverHeadDto;

/**
 * @author jgosala
 *
 */
public interface CostGroupDetailService {
	
	List<CostGroupDetailDto> getCostGroupCostCodeList(Long eorId, Long costGroupId, String tk1Value, Long categoryTypeId);
	
	List<CostGroupOverHeadDto> getCostGroupOverHeadList(Long costGroupId, Long eorId, Long categoryTypeId);
	
	CostGroupOverHeadDto saveOrUpdateCostGroupOverHead(CostGroupOverHeadDto costGroupOverHeadDto) throws Exception;
	
	CostGroupDetailDto saveOrUpdateCostGroupDetail(CostGroupDetailDto costGroupDetailDto) throws Exception;
}
