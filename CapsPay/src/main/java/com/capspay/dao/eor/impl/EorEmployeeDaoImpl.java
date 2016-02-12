package com.capspay.dao.eor.impl;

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

import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dto.eor.EorEmployeeSearchDto;
/**
 * DB layer for pr_gl_acct(GLAccount) table
 * 
 * @author svangara
 * 
 */
@Repository
public class EorEmployeeDaoImpl implements EorEmployeeDao {
	
	private static final Logger logger = LoggerFactory.getLogger(EorEmployeeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<EorEmployeeSearchDto> getEorEmpolyeeSearchList(Integer eorId,
			String searchType, String searchBy, Integer startIndex,
			Integer pageSize, String sortParams) {
		logger.info("EorEmployeeDaoImpl -> getEorEmpolyeeSearchList");
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("searchType", searchType);
		params.put("searchBy", searchBy);
		params.put("sortParams", sortParams);
		params.put("startIndex", startIndex);
		params.put("pageSize", pageSize);
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeMatchSSN", params);
	}
	
	/*@Override
	public List<GLAccountDto> getGLAccountList(Integer page, Integer startIndex, Integer pageSize, String sortParams, String filterParams) {
		logger.info("GLAccountDaoImpl -> getGLAccountList");
		
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("sortParams", sortParams);
		parameterMap.put("startIndex", startIndex);
		parameterMap.put("filterParams", filterParams);
		return sessionTemplate.selectList("glAccountSqlMap.getGLAccountList", parameterMap);
	}*/
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}
