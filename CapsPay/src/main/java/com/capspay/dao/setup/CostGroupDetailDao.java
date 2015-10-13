package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.CostCodeDto;
import com.capspay.dto.setup.CostGroupDetailDto;
import com.capspay.dto.setup.CostGroupOverHeadDto;
import com.capspay.model.setup.CostCode;
import com.capspay.model.setup.CostGroupDetail;
import com.capspay.model.setup.CostGroupOverHead;

/**
 * @author jgosala
 *
 */
public interface CostGroupDetailDao {
	
	List<CostGroupDetailDto> getCostGroupDetailList(Long eorId, Long costGroupId, String tk1Value, Long categoryTypeId, String tk2Value,
			String tk3Value, String tk4Value, String tk5Value);
	
	List<CostGroupOverHeadDto> getCostGroupOverHeadList(Long costGroupId, Long eorId, Long categoryTypeId);
	
	CostGroupOverHead saveOrUpdateCostGroupOverHead(CostGroupOverHead costGroupOverHead);
	
	CostGroupDetail saveOrUpdateCostGroupDetail(CostGroupDetail CostGroupDetail);
	
	Long checkCostGroupDetailAlternateKey(Long costCodeId, Long costGroupId);
	
	CostCodeDto checkCostCodeId(Long eorId, String tk1Value, String accountType);
	
	CostCode saveOrUpdateCostCode(CostCode costCode);
}
