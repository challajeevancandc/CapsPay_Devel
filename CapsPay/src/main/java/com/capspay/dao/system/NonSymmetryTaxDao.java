package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.system.NonSymmetryTaxClientDto;
import com.capspay.dto.system.NonSymmetryTaxDto;
import com.capspay.model.system.NonSymmetryTax;
import com.capspay.model.system.NonSymmetryTaxClient;

public interface NonSymmetryTaxDao {
	
	List<NonSymmetryTaxDto> getNonSymmetryTaxList();

	List<NonSymmetryTaxClientDto> getNonSymmetryTaxClientListForTax(Long nonSymmetryTaxId);
	
	NonSymmetryTax saveOrUpdateNonSymmetryTax(NonSymmetryTax nonSymmetryTax);
	
	void deleteNonSymmetryTaxClientListForTax(Long nonSymmetryTaxId, Integer updateUser);
	
	NonSymmetryTaxClient saveNonSymmetryTaxClient(NonSymmetryTaxClient nonSymmetryTaxClient);
}
