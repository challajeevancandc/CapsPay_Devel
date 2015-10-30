package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.FeeTypeComboDto;
import com.capspay.dto.setup.FeeTypeDto;
import com.capspay.dto.setup.FeeWorkersCompensationDto;

public interface FeeTypeService {

	List<FeeTypeDto> getFeeTypeList(Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) throws Exception;

	Long getTotalFeeType(String filter) throws Exception;

	FeeTypeDto saveOrUpdateFeeType(FeeTypeDto feeTypeDto) throws Exception;
	
	List<FeeTypeComboDto> getFeeTypeComboList(String feeType) throws Exception;
	
//	List<FeeTypeComboDto> getFeeTypeComboList(String filterParam) throws Exception;
	
	List<FeeWorkersCompensationDto> getFeeWcCompList(Long feeTypeId) throws Exception;
}
