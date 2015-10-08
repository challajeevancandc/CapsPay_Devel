package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.FeeTypeComboDto;
import com.capspay.model.setup.FeeType;

public interface FeeTypeDao {

	List<FeeType> getFeeTypeList(Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection,String filter);

	Long getTotalFeeType(String filter);

	FeeType saveOrUpdateFeeType(FeeType feeType);

	List<FeeTypeComboDto> getFeeTypeComboList(String feeType);
}
