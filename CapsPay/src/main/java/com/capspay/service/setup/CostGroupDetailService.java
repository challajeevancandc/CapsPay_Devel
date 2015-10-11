package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.CostGroupDetailDto;

/**
 * @author jgosala
 *
 */
public interface CostGroupDetailService {
	
	List<CostGroupDetailDto> getCostGroupCostCodeList(Long costGroupId, String costCode, Long categoryTypeId);
}
