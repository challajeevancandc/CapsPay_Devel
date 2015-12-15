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

	List<CostGroupDetailDto> getCostGroupDetailList(Integer eorId, Integer costGroupId, String tk1Value, Integer categoryTypeId, String tk2Value, String tk3Value, String tk4Value, String tk5Value);

	List<CostGroupOverHeadDto> getCostGroupOverHeadList(Integer costGroupId, Integer eorId, Integer categoryTypeId);

	CostGroupOverHead saveOrUpdateCostGroupOverHead(CostGroupOverHead costGroupOverHead);

	CostGroupDetail saveOrUpdateCostGroupDetail(CostGroupDetail CostGroupDetail);

	Integer checkCostGroupDetailAlternateKey(Integer costCodeId, Integer costGroupId);

	CostCodeDto checkCostCodeId(Integer eorId, String tk1Value, String accountType);

	CostCode saveOrUpdateCostCode(CostCode costCode);
}
