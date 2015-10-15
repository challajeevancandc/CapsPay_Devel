package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.ConsecDayPayBandComboDto;
import com.capspay.dto.rules.ConsecDayPayBandDto;

public interface ConsecDayPayBandService {

	List<ConsecDayPayBandComboDto> getConsecDayPayBandComboList() throws Exception;
	
	List<ConsecDayPayBandDto> getConsecDayPayBandList() throws Exception;
	
	ConsecDayPayBandDto saveOrUpdateConsecDayPayBand(ConsecDayPayBandDto consecDayPayBandDto) throws Exception;
}
