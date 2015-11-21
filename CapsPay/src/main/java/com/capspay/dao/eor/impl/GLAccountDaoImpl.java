package com.capspay.dao.eor.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.GLAccountDao;
import com.capspay.dto.eor.GLAccountDto;
import com.capspay.model.eor.GLAccount;
/**
 * DB layer for pr_gl_acct(GLAccount) table
 * 
 * @author svangara
 * 
 */
@Repository
public class GLAccountDaoImpl implements GLAccountDao {
	private static final Logger logger = LoggerFactory.getLogger(GLAccountDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<GLAccountDto> getGLAccountList(Integer page, Integer startIndex,Integer pageSize, String sortColumn, String sortDirection,String filter) {
		logger.info("GLAccountDaoImpl -> getGLAccountList");
		if ((sortColumn == null) || (sortColumn.length() < 1)) {
			sortColumn = "t1.GL_ACCT ";
		}
//		String sortDir = dmodel.getSortDir();
		if ((sortDirection == null) || (sortDirection.length() < 1)) {
			sortDirection = "ASC";
		}

		String orderCols = null;
		if ("Description".equalsIgnoreCase(sortColumn)) {
			orderCols = "t1.DESCRIPTION "+ sortDirection;
		} 
		else {
			orderCols = "t1.GL_ACCT " + sortDirection;
		} 
		System.out.println(orderCols);
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("orderCols", orderCols);
		parameterMap.put("startIndex", startIndex);
		return sessionTemplate.selectList("glAccountSqlMap.getGLAccountList", parameterMap);
	}

	public Long getTotalGLAccount() {
		logger.info("GLAccountDaoImpl -> getTotalGLAccount");
		return sessionTemplate.selectOne("glAccountSqlMap.getTotalGLAccount");
	}

	/**
	 * saving or update GLAccount data to database .
	 */
	@Override
	public GLAccount saveOrUpdateGLAccount(GLAccount glAccount) {
		glAccount = entityManager.merge(glAccount);
		return glAccount;
	}

	/**
	 * to get the all GLAccount combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<GLAccount> getGLAccountComboList(String filterParam) {
		List<GLAccount> glAccountComboList = new ArrayList<GLAccount>();
		logger.info("GLAccountDaoImpl -> getGLAccountComboList");
		glAccountComboList=(List<GLAccount>) entityManager.createNamedQuery(GLAccount.GET_GLACCOUNT_COMBO_LIST_BY_EOR).getResultList();
		return glAccountComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
