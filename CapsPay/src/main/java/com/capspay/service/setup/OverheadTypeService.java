package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.OverheadTypeComboDto;
import com.capspay.dto.setup.OverheadTypeDto;

public interface OverheadTypeService {

	List<OverheadTypeDto> getOverheadTypeList(Long ideor);

	OverheadTypeDto saveOrUpdateOverheadType(OverheadTypeDto overheadTypeDto);

	List<OverheadTypeComboDto> getOverheadTypeComboList(Long ideor,
			String filterParam);
}
