package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.NightPremiumDetailDto;

public interface NightPremiumDetailService {

	List<NightPremiumDetailDto> getNightPremiumDetailList(Long nightPremiumId);

	NightPremiumDetailDto saveOrUpdateNightPremiumDetail(NightPremiumDetailDto nightPremiumDetailDto);
}
