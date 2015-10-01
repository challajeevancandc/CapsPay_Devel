package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.setup.UnionDto;

public interface UnionService {

	List<UnionDto> getUnionList();

	UnionDto saveOrUpdateUnion(UnionDto unionDto);

	List<UnionComboDto> getUnionComboList(String filterParam);
	
	List<UnionComboDto> getUnionComboListByContractType(String contractType);
}
