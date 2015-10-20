package com.capspay.dao.rules;

import java.util.Date;
import java.util.List;

import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.FringeRuleLineDetailDto;
import com.capspay.dto.rules.FringeRuleLineDto;
import com.capspay.dto.rules.VendorDto;
import com.capspay.model.rules.FringeRuleLine;
import com.capspay.model.rules.FringeRuleLineDetail;

public interface FringeRuleLineDao {
	
	List<FringeRuleLineDto> getFringeRuleLineList(Long fringeRuleId);

	FringeRuleLineDetailDto getFringeRuleLineDetails(Long fringeLineId, Date effectiveDate);

	FringeRuleLine saveOrUpdateFringeRuleLine(FringeRuleLine fringeRuleLine);
	
	FringeRuleLineDetail saveOrUpdateFringeRuleLineDetail(FringeRuleLineDetail fringeRuleLineDetail);
	
	List<RulesEffectiveDateComboDto> getFringeLineEffectiveDateList(Long fringeLineId);
	
	List<VendorDto> getVendorList(String vendorName, String vendorNumber, Long eorId);
}
