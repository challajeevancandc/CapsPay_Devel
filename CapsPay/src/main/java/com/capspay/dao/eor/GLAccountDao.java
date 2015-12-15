package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.GLAccountDto;
import com.capspay.model.eor.GLAccount;

public interface GLAccountDao {

	List<GLAccountDto> getGLAccountList(Integer page, Integer startIndex, Integer pageSize, String sortParams, String filterParams);

	Integer getTotalGLAccount(String filterParams);

	GLAccount saveOrUpdateGLAccount(GLAccount glAccount);

	List<GLAccount> getGLAccountComboList(String filterParam);
}
