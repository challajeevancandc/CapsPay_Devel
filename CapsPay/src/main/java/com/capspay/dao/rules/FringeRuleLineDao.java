package com.capspay.dao.rules;

import java.util.Date;
import java.util.List;

import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.FringeLineDetailWelfareDaysDto;
import com.capspay.dto.rules.FringeRuleLineDetailDto;
import com.capspay.dto.rules.FringeRuleLineDto;
import com.capspay.model.rules.FringeLineDetailWelfareDays;
import com.capspay.model.rules.FringeRuleLine;
import com.capspay.model.rules.FringeRuleLineDetail;

public interface FringeRuleLineDao {
	
	List<FringeRuleLineDto> getFringeRuleLineList(Integer fringeRuleId);

	FringeRuleLineDetailDto getFringeRuleLineDetails(Integer fringeLineId, Date effectiveDate);

	FringeRuleLine saveOrUpdateFringeRuleLine(FringeRuleLine fringeRuleLine);
	
	FringeRuleLineDetail saveOrUpdateFringeRuleLineDetail(FringeRuleLineDetail fringeRuleLineDetail);
	
	List<RulesEffectiveDateComboDto> getFringeLineEffectiveDateList(Integer fringeLineId);
	
	List<FringeRuleLineDetailDto> getFringeRuleLineDetailList(Integer fringeLineId);

	List<FringeRuleLineDto> getFringeRuleLines(Integer fringeRuleId);

	List<FringeLineDetailWelfareDaysDto> getFringeLineDetailWelfareDays(Integer fringeLineDetailId) throws Exception;

	void saveOrUpdateFringeRuleLineWelfareDays(FringeLineDetailWelfareDays fringeLineDetailWelfareDays);
}
