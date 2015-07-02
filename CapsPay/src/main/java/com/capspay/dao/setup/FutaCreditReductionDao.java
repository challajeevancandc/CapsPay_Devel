package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.FutaCreditReduction;

public interface FutaCreditReductionDao {

	List<FutaCreditReduction> getFutaCreditReductionList();

	FutaCreditReduction saveOrUpdateFutaCreditReduction(
			FutaCreditReduction futaCreditReduction);
}
