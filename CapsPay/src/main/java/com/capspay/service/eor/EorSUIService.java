package com.capspay.service.eor;


import java.util.List;

import com.capspay.dto.eor.EorSUIDto;

public interface EorSUIService {

	List<EorSUIDto> getEorSUIList(Long eorId, Integer year) throws Exception;

	EorSUIDto saveOrUpdateEorSUI(EorSUIDto eorSUIDto) throws Exception;
	
	List<Object[]> getYearComboList(Long eorId, String filterParam) throws Exception;
}
