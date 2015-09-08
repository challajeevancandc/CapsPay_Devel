package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.OverheadType;

public interface OverheadTypeDao {

	List<OverheadType> getOverheadTypeList(Long ideor);

	OverheadType saveOrUpdateOverheadType(OverheadType overheadType);

	List<OverheadType> getOverheadTypeComboList(Long ideor, String filterParam);
}
