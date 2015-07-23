package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.combo.NightPremiumComboDto;
import com.capspay.dto.rules.NightPremiumDto;

public interface NightPremiumService {

	List<NightPremiumDto> getNightPremiumList();

	NightPremiumDto saveOrUpdateNightPremium(NightPremiumDto nightPremiumDto);
	
	List<NightPremiumComboDto> getNightPremiumComboList();
}
