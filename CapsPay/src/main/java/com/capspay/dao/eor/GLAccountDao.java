package com.capspay.dao.eor;

import java.util.List;

import com.capspay.model.eor.GLAccount;

public interface GLAccountDao {

	List<GLAccount> getGLAccountList(Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter);

	Long getTotalGLAccount(String filter);

	GLAccount saveOrUpdateGLAccount(GLAccount glAccount);

	List<GLAccount> getGLAccountComboList(String filterParam);
}
