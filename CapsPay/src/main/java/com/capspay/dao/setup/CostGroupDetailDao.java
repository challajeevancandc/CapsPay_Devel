package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.CostGroupDetailDto;
import com.capspay.dto.setup.CostGroupOverHeadDto;
import com.capspay.model.setup.CostGroupOverHead;

/**
 * @author jgosala
 *
 */
public interface CostGroupDetailDao {
	
	List<CostGroupDetailDto> getCostGroupDetailList(Long costGroupId, String costCode, Long categoryTypeId);
	
	List<CostGroupOverHeadDto> getCostGroupOverHeadList(Long costGroupId, Long eorId, Long categoryTypeId);
	
	CostGroupOverHead saveOrUpdateCostGroupOverHead(CostGroupOverHead costGroupOverHead);
}
