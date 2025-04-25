package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.FutaCreditReductionBCRDto;
import com.capspay.dto.setup.FutaCreditReductionDto;

public interface FutaCreditReductionService {

	List<FutaCreditReductionDto> getFutaCreditReductionList() throws Exception;

	FutaCreditReductionDto saveOrUpdateFutaCreditReduction(FutaCreditReductionDto futaCreditReductionDto) throws Exception;

	List<FutaCreditReductionBCRDto> getFutaCreditReductionBCRBillingList() throws Exception;
	FutaCreditReductionBCRDto saveOrUpdateFutaCreditReductionBCR(FutaCreditReductionBCRDto futaCreditReductionBCRDto) throws Exception;
}
