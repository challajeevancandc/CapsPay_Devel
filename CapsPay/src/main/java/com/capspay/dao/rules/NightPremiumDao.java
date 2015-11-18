package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.NightPremiumDto;
import com.capspay.model.rules.NightPremium;

public interface NightPremiumDao {

	List<NightPremiumDto> getNightPremiumList();

	NightPremium saveOrUpdateNightPremium(NightPremium nightPremium);
	
	List<NightPremium> getNightPremiumComboList();
}
