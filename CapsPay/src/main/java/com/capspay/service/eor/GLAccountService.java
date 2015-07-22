package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.combo.GLAccountComboDto;
import com.capspay.dto.eor.GLAccountDto;

public interface GLAccountService {

	List<GLAccountDto> getGLAccountList(Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter);

	Long getTotalGLAccount(String filter);

	GLAccountDto saveOrUpdateGLAccount(GLAccountDto glAccountDto);
	
	List<GLAccountComboDto> getGLAccountComboList(String filterParam);
}
