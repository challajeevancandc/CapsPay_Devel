package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.FutaCreditReductionDto;

public interface FutaCreditReductionService {

	List<FutaCreditReductionDto> getFutaCreditReductionList() throws Exception;

	FutaCreditReductionDto saveOrUpdateFutaCreditReduction(FutaCreditReductionDto futaCreditReductionDto) throws Exception;
}
