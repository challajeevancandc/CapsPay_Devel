package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.combo.GLAccountComboDto;
import com.capspay.dto.eor.GLAccountDto;

public interface GLAccountService {

	List<GLAccountDto> getGLAccountList(Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter) throws Exception;

	Long getTotalGLAccount(String filter) throws Exception;

	GLAccountDto saveOrUpdateGLAccount(GLAccountDto glAccountDto) throws Exception;
	
	List<GLAccountComboDto> getGLAccountComboList(String filterParam) throws Exception;
}
