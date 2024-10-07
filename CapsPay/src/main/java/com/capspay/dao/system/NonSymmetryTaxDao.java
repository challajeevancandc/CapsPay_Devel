package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.combo.HeadTaxComboDto;
import com.capspay.dto.system.NonSymmetryTaxClientDto;
import com.capspay.dto.system.NonSymmetryTaxDto;
import com.capspay.model.system.NonSymmetryTax;
import com.capspay.model.system.NonSymmetryTaxCitizenStatus;
import com.capspay.model.system.NonSymmetryTaxClient;
import com.capspay.model.system.NonSymmetryTaxEmployeeType;

public interface NonSymmetryTaxDao {

	List<NonSymmetryTaxDto> getNonSymmetryTaxList();

	List<NonSymmetryTaxClientDto> getNonSymmetryTaxClientListForTax(Integer nonSymmetryTaxId);

	NonSymmetryTax saveOrUpdateNonSymmetryTax(NonSymmetryTax nonSymmetryTax);

	void deleteNonSymmetryTaxEmployeeTypeListForTax(Integer nonSymmetryTaxId,Integer updateUser);
	
	void deleteNonSymmetryTaxClientListForTax(Integer nonSymmetryTaxId,Integer updateUser);

	NonSymmetryTaxClient saveNonSymmetryTaxClient(NonSymmetryTaxClient nonSymmetryTaxClient);
	
	NonSymmetryTaxEmployeeType saveNonSymmetryTaxEmployeeType(NonSymmetryTaxEmployeeType nonSymmetryTaxEmployeeType);
	
	List<HeadTaxComboDto> getHeadTaxComboList();

	void deleteNonSymmetryTaxCitizenStatusListForTax(Integer nonSymmetryTaxId, Integer updateUser);

	NonSymmetryTaxCitizenStatus saveNonSymmetryTaxCitizenStatus(NonSymmetryTaxCitizenStatus nonSymmetryTaxCitizenStatus);
}
