package com.capspay.dao.rules;

import java.util.List;

import com.capspay.model.rules.NightPremiumDetail;

public interface NightPremiumDetailDao {

	List<NightPremiumDetail> getNightPremiumDetailList(Integer nightPremiumId);

	NightPremiumDetail saveOrUpdateNightPremiumDetail(NightPremiumDetail nightPremiumDetail);
}
