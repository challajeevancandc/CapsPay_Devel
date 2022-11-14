package com.capspay.dao.setup;

import java.util.List;
import java.util.Map;

import com.capspay.dto.setup.CostCodeDto;
import com.capspay.dto.setup.CostCodeExportDataVO;
import com.capspay.dto.setup.CostGroupDetailDto;
import com.capspay.dto.setup.CostGroupOverHeadDto;
import com.capspay.dto.setup.OverheadExportDataVO;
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

	List<CostCodeExportDataVO> getCostGroupCostCodeExportData(Integer eorId, Integer costGroupId, String tk1Value,
			Integer categoryTypeId)throws Exception;

	Map<String, Integer> getOverheadTypeData(Integer eorId) throws Exception;

	List<OverheadExportDataVO> getOverheadExportData(Integer eorId, Integer costGroupId, String tk1Value,
			Integer categoryTypeId)throws Exception;

	void deleteCostGroupDetails(List<CostGroupDetailDto> costGroupDetailDto);

	void deleteCostGroupOverheadType(List<CostGroupOverHeadDto> costGroupOverHeadDto);
}
