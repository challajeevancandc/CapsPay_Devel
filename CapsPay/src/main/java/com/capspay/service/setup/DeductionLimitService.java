package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.DeductionLimitDto;

public interface DeductionLimitService {

	List<DeductionLimitDto> getDeductionLimitList() throws Exception;

	DeductionLimitDto saveOrUpateDeductionLimit(DeductionLimitDto deductionLimitDto) throws Exception;

}
