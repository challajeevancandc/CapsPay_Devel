package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.OverheadTypeComboDto;
import com.capspay.model.setup.OverheadType;

public interface OverheadTypeDao {

	List<OverheadType> getOverheadTypeList(Long eorId);

	OverheadType saveOrUpdateOverheadType(OverheadType overheadType);

	List<OverheadTypeComboDto> getOverheadTypeComboList(Long eorId);
}
