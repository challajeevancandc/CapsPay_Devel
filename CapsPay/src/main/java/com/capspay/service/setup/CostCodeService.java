package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.CostCodeComboDto;

public interface CostCodeService {

	List<CostCodeComboDto> getCostCodeComboList(String tk1Value, String tk2Value, String tk3Value, String tk4Value, String tk5Value) throws Exception;
}
