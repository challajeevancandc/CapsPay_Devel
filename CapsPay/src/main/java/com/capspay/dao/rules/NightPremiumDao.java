package com.capspay.dao.rules;

import java.util.List;

import com.capspay.model.rules.NightPremium;

public interface NightPremiumDao {

	List<NightPremium> getNightPremiumList();

	NightPremium saveOrUpdateNightPremium(NightPremium nightPremium);
	
	List<NightPremium> getNightPremiumComboList();
}
