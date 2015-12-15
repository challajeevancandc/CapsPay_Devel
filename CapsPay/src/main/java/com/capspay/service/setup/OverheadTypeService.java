package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.OverheadTypeComboDto;
import com.capspay.dto.setup.OverheadTypeDto;

public interface OverheadTypeService {

	List<OverheadTypeDto> getOverheadTypeList(Integer eorId) throws Exception;

	OverheadTypeDto saveOrUpdateOverheadType(OverheadTypeDto overheadTypeDto) throws Exception;

	List<OverheadTypeComboDto> getOverheadTypeComboList(Integer eorId) throws Exception;
}
