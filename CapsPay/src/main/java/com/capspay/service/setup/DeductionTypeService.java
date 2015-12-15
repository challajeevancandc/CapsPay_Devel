package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.dto.setup.DeductionTypeDto;

public interface DeductionTypeService {

	List<DeductionTypeDto> getDeductionTypeList(Integer deductionClassId) throws Exception;

	DeductionTypeDto saveOrUpateDeductionType(DeductionTypeDto deductionTypeDto) throws Exception;

	List<DeductionTypeComboDto> getDeductionTypeComboList() throws Exception;
}
