package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.DeductionLimitDto;
import com.capspay.model.setup.DeductionLimit;

public interface DeductionLimitDao {

	List<DeductionLimitDto> getDeductionLimitList();

	DeductionLimit saveOrUpateDeductionLimit(DeductionLimit deductionLimit);
}
