package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.FeeTypeComboDto;
import com.capspay.dto.setup.FeeTypeDto;
import com.capspay.dto.setup.FeeWorkersCompensationDto;
import com.capspay.model.setup.FeeType;
import com.capspay.model.setup.FeeWorkersCompensation;

public interface FeeTypeDao {

	List<FeeTypeDto> getFeeTypeList(Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection,String filter);

	Long getTotalFeeType(String filter);

	FeeType saveOrUpdateFeeType(FeeType feeType);
	
	void deleteAllFeeWorkersCompensations(Long feeTypeId);
	
	FeeWorkersCompensation saveFeeWorkersCompensation(FeeWorkersCompensation feeWorkersCompensation);

	List<FeeTypeComboDto> getFeeTypeComboList(String feeType, Long feeTypeId, Integer isGlBreakdown);
	
	List<FeeWorkersCompensationDto> getFeeWcCompList(Long feeTypeId);
}
