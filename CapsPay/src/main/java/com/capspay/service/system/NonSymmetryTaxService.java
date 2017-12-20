package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.combo.HeadTaxComboDto;
import com.capspay.dto.system.NonSymmetryTaxClientDto;
import com.capspay.dto.system.NonSymmetryTaxDto;

public interface NonSymmetryTaxService {

	List<NonSymmetryTaxDto> getNonSymmetryTaxList() throws Exception;

	List<NonSymmetryTaxClientDto> getNonSymmetryTaxClientListForTax(Integer nonSymmetryTaxId) throws Exception;

	NonSymmetryTaxDto saveOrUpdateNonSymmetryTax(NonSymmetryTaxDto nonSymmetryTaxDto) throws Exception;
	
	List<HeadTaxComboDto> getHeadTaxComboList() throws Exception;

}
