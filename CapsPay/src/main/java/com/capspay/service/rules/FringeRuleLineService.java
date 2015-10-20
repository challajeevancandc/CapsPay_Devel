package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.FringeRuleLineDetailDto;
import com.capspay.dto.rules.FringeRuleLineDto;
import com.capspay.dto.rules.VendorDto;

public interface FringeRuleLineService {

	List<FringeRuleLineDto> getFringeRuleLineList(Long fringeRuleId) throws Exception;

	FringeRuleLineDetailDto getFringeRuleLineDetails(Long fringeLineId, String effectiveDate) throws Exception;

	FringeRuleLineDto saveOrUpdateFringeRuleLine(FringeRuleLineDto fringeRuleLineDto) throws Exception;
	
	List<RulesEffectiveDateComboDto> getOtRuleEffectiveDateList(Long fringeLineId) throws Exception;
	
	List<VendorDto> getVendorList(String vendorName, String vendorNumber, Long eorId) throws Exception;

}
