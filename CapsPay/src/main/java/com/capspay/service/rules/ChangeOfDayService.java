package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.ChangeOfDayComboDto;
import com.capspay.dto.rules.ChangeOfDayDto;


public interface ChangeOfDayService {

	List<ChangeOfDayComboDto> getChangeOfDayComboList();
	
	List<ChangeOfDayDto> getChangeOfDayList();
	
	ChangeOfDayDto saveOrUpdateChangeOfDay(ChangeOfDayDto changeOfDayDto);
	
	
}
