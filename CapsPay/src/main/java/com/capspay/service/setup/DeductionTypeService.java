package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.dto.setup.DeductionTypeDto;

public interface DeductionTypeService {

	List<DeductionTypeDto> getDeductionTypeList(Long deductionClassId);

	DeductionTypeDto saveOrUpateDeductionType(DeductionTypeDto deductionTypeDto);

	List<DeductionTypeComboDto> getDeductionTypeComboList();
}
