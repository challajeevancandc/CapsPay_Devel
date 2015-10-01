package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.UnionComboDto;
import com.capspay.model.setup.Union;

public interface UnionDao {

	List<Union> getUnionList();

	Union saveOrUpdateUnion(Union union);

	List<UnionComboDto> getUnionComboList(String filterParam);
	
	List<UnionComboDto> getUnionComboListByContractType(String contractType);
}
