package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.FeeTypeComboDto;
import com.capspay.dto.setup.FeeTypeDto;
import com.capspay.dto.setup.FeeWorkersCompensationDto;
import com.capspay.model.setup.FeeType;
import com.capspay.model.setup.FeeWorkersCompensation;

public interface FeeTypeDao {

	List<FeeTypeDto> getFeeTypeList(Integer page, Integer startIndex, Integer pageSize, String orderCols, String filterParams);

	Integer getTotalFeeType(String filterParams);

	FeeType saveOrUpdateFeeType(FeeType feeType);

	void deleteAllFeeWorkersCompensations(Integer feeTypeId);

	FeeWorkersCompensation saveFeeWorkersCompensation(FeeWorkersCompensation feeWorkersCompensation);

	List<FeeTypeComboDto> getFeeTypeComboList(String feeType, Integer feeTypeId,Integer isGlBreakdown, Integer isBatchFee);

	List<FeeWorkersCompensationDto> getFeeWcCompList(Integer feeTypeId);
}
