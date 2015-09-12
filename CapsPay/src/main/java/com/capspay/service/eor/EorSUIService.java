package com.capspay.service.eor;


import java.util.List;

import com.capspay.dto.eor.EorSUIDto;

public interface EorSUIService {

	List<EorSUIDto> getEorSUIList(Long eorId, Integer year);

	EorSUIDto saveOrUpdateEorSUI(EorSUIDto eorSUIDto);

	//List<Integer> getYearComboList1(Long eorId, String filterParam);
	
	List<Object[]> getYearComboList(Long eorId, String filterParam);
}
