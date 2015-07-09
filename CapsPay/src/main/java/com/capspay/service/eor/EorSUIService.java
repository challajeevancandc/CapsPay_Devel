package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.EorSUIDto;

public interface EorSUIService {

	List<EorSUIDto> getEorSUIList(Long ideor, Integer year);

	EorSUIDto saveOrUpdateEorSUI(EorSUIDto eorSUIDto);

	List<EorSUIDto> getYearComboList(Long ideor, String filterParam);
}
