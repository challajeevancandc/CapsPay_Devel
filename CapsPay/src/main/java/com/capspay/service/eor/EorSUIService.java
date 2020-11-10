package com.capspay.service.eor;


import java.util.List;

import com.capspay.dto.combo.YearDto;
import com.capspay.dto.eor.EorSUIDto;

public interface EorSUIService {

	List<EorSUIDto> getEorSUIList(Integer eorId, Integer year) throws Exception;

	EorSUIDto saveOrUpdateEorSUI(EorSUIDto eorSUIDto) throws Exception;
	
	List<YearDto> getYearComboList(Integer eorId, String filterParam) throws Exception;
	
	void saveOrUpdateEorSuiList(List<EorSUIDto> eorSUIList) throws Exception;
	
}
