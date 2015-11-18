package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.NightPremiumComboDto;
import com.capspay.dto.rules.NightPremiumDto;

public interface NightPremiumService {

	List<NightPremiumDto> getNightPremiumList() throws Exception;

	NightPremiumDto saveOrUpdateNightPremium(NightPremiumDto nightPremiumDto) throws Exception;
	
	List<NightPremiumComboDto> getNightPremiumComboList() throws Exception;
}
