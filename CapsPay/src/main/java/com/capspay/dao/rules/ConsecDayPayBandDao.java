package com.capspay.dao.rules;

import java.util.Date;
import java.util.List;

import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ConsecDayPayBandDetailDto;
import com.capspay.dto.rules.ConsecDayPayBandDto;
import com.capspay.model.rules.ConsecDayPayBand;
import com.capspay.model.rules.ConsecDayPayBandDetail;

public interface ConsecDayPayBandDao {

	List<ConsecDayPayBand> getConsecDayPayBandComboList();
	
	List<ConsecDayPayBandDto> getConsecDayPayBandList();
	
	ConsecDayPayBand saveOrUpdateConsecDayPayBand(ConsecDayPayBand consecDayPayBand);
	
	ConsecDayPayBandDetail saveOrUpdateConsecDayPayBandDetail(ConsecDayPayBandDetail consecDayPayBandDetail);
	
	List<ConsecDayPayBandDetailDto> getConsecDayPayBandDetailList(Integer consecutiveDayPayBandId, Date effectiveDate);

	List<RulesEffectiveDateComboDto> getConsecDayPayBandRuleEfectiveDateList(Integer consecutiveDayPayBandId);
}
