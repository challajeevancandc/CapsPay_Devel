package com.capspay.service.eor;

import java.util.List;
import com.capspay.dto.eor.EorDto;
import com.capspay.model.eor.Eor;

public interface EorService {

	List<Eor> getEorComboList(String filterParam);
	List<EorDto> getEorList();
	EorDto saveOrUpdateEor(EorDto eorDto);
	
}
