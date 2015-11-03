package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.DeductionLimit;

public interface DeductionLimitDao {

	List<DeductionLimit> getDeductionLimitList();

	DeductionLimit saveOrUpateDeductionLimit(DeductionLimit deductionLimit);
}
