package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.FutaCreditReductionBCRDto;
import com.capspay.model.setup.FutaCreditReduction;
import com.capspay.model.setup.FutaCreditReductionBCRBilling;

public interface FutaCreditReductionDao {

	List<FutaCreditReduction> getFutaCreditReductionList();

	FutaCreditReduction saveOrUpdateFutaCreditReduction(FutaCreditReduction futaCreditReduction);
	List<FutaCreditReductionBCRDto> getFutaCreditReductionBCRBillingList();
	FutaCreditReductionBCRBilling saveOrUpdateFutaCreditReductionBCR(FutaCreditReductionBCRBilling futaCreditReductionBCRBilling);
	Integer checkFutaCreditReductionBCRBillingExistsOrNot(FutaCreditReductionBCRDto futaCreditReductionBCRDto);
}
