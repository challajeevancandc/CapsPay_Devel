package com.capspay.service.setup;

import java.util.List;
import java.util.Map;

import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.combo.CostCodeComboDto;
import com.capspay.dto.setup.CostCodeExportDataVO;
import com.capspay.dto.setup.CostGroupDetailDto;
import com.capspay.dto.setup.CostGroupOverHeadDto;
import com.capspay.dto.setup.OverheadExportDataVO;

/**
 * @author jgosala
 *
 */
public interface CostGroupDetailService {
	
	List<CostGroupDetailDto> getCostGroupCostCodeList(Integer eorId, Integer costGroupId, String tk1Value, Integer categoryTypeId);
	
	List<CostGroupOverHeadDto> getCostGroupOverHeadList(Integer costGroupId, Integer eorId, Integer categoryTypeId);
	
	CostGroupOverHeadDto saveOrUpdateCostGroupOverHead(CostGroupOverHeadDto costGroupOverHeadDto) throws Exception;
	
	CostGroupDetailDto saveOrUpdateCostGroupDetail(CostGroupDetailDto costGroupDetailDto) throws Exception;
	
	List<CostCodeExportDataVO> getCostGroupCostCodeExportData(Integer eorId, Integer costGroupId, String tk1Value, Integer categoryTypeId)throws Exception;

	CostCodeComboDto getCostCodeComboListByTKValueAndCatType(String tk1Value, String accountType, String desc,
			Integer eorId, Integer costGroupId) throws Exception;

	Map<String, Integer> getOverheadTypeData(Integer eorId) throws Exception;

	List<OverheadExportDataVO> getOverheadExportData(Integer eorId, Integer costGroupId, String tk1Value,
			Integer categoryTypeId) throws Exception;

	List<CategoryTypeComboDto> fetchAllCostCodeDetails(Integer eorId) throws Exception;

	String deleteCostGroupDetails(List<CostGroupDetailDto> costGroupDetailDto);

	String deleteCostGroupOverheadType(List<CostGroupOverHeadDto> costGroupOverHeadDto);
	
}
