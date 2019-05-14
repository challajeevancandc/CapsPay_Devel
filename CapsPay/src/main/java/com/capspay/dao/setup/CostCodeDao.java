package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.combo.CostCodeComboDto;

public interface CostCodeDao {

	List<CostCodeComboDto> getCostCodeComboList(String tk1Value, String tk2Value, String tk3Value, String tk4Value, String tk5Value);

	CostCodeComboDto getCostCodeComboListByTKValueAndCatType(String tk1Value, String accountType, String desc, Integer eorId, Integer costGroupId);

	List<CategoryTypeComboDto> fetchAllCostCodeDetails(Integer eorId);
}
