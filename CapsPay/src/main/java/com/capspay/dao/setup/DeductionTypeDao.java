package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.dto.setup.DeductionTypeDto;
import com.capspay.model.setup.DeductionType;

public interface DeductionTypeDao {

	List<DeductionTypeDto> getDeductionTypeList(Integer deductionClassId);

	DeductionType saveOrUpateDeductionType(DeductionType deductionType);

	List<DeductionTypeComboDto> getDeductionTypeComboList();
}
