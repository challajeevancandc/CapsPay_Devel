package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.FeeTypeComboDto;
import com.capspay.dto.setup.FeeTypeDto;

public interface FeeTypeService {

	List<FeeTypeDto> getFeeTypeList(Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter);

	Long getTotalFeeType(String filter);

	FeeTypeDto saveOrUpdateFeeType(FeeTypeDto feeTypeDto);
	
	List<FeeTypeComboDto> getFeeTypeComboList(String feeType);
	
//	List<FeeTypeComboDto> getFeeTypeComboList(String filterParam);
}
