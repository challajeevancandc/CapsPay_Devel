package com.capspay.service.rules;

import java.sql.Date;
import java.util.List;

import com.capspay.dto.combo.ChangeOfDayComboDto;
import com.capspay.dto.rules.ChangeOfDayDto;
import com.capspay.dto.rules.ChangeOfDayRuleDetailDto;


public interface ChangeOfDayService {

	List<ChangeOfDayComboDto> getChangeOfDayComboList() throws Exception;
	
	List<ChangeOfDayDto> getChangeOfDayList() throws Exception;
	
	List<ChangeOfDayRuleDetailDto> getChangeOfDayRuleDetailList(Long changeOfDayId, Date effectiveDate) throws Exception;
	
	ChangeOfDayDto saveOrUpdateChangeOfDay(ChangeOfDayDto changeOfDayDto) throws Exception;
	
}
