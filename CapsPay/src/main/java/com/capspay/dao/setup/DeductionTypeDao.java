package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.dto.setup.DeductionTypeDto;
import com.capspay.model.common.DeductionClass;
import com.capspay.model.setup.DeductionType;

public interface DeductionTypeDao {

	List<DeductionTypeDto> getDeductionTypeList(Long deductionClassId);

	DeductionType saveOrUpateDeductionType(DeductionType deductionType);

	DeductionClass getDeductionClassById(final Long deductionClassId);
	
	List<DeductionTypeComboDto> getDeductionTypeComboList();
}
