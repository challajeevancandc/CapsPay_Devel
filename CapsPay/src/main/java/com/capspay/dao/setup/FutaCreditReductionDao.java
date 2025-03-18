package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.FutaCreditReduction;
import com.capspay.model.setup.FutaCreditReductionBCRBilling;

public interface FutaCreditReductionDao {

	List<FutaCreditReduction> getFutaCreditReductionList();

	FutaCreditReduction saveOrUpdateFutaCreditReduction(FutaCreditReduction futaCreditReduction);
	List<FutaCreditReductionBCRBilling> getFutaCreditReductionBCRBillingList();
	FutaCreditReductionBCRBilling saveOrUpdateFutaCreditReductionBCR(FutaCreditReductionBCRBilling futaCreditReductionBCRBilling);
}
