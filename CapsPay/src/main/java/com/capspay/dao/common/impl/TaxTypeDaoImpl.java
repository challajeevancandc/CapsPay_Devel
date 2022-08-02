package com.capspay.dao.common.impl;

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

import com.capspay.dao.common.TaxTypeDao;
import com.capspay.dto.common.TaxTypeDto;
import com.capspay.service.common.impl.TaxTypeServiceImpl;

/**
 * @author svangara
 *
 */
@Repository
public class TaxTypeDaoImpl implements TaxTypeDao {

	private static final Logger logger = LoggerFactory.getLogger(TaxTypeServiceImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<TaxTypeDto> getTaxTypeComboList() {		
		logger.info("TaxTypeDaoImpl -> getTaxTypeComboList");
		return sessionTemplate.selectList("taxTypeSqlMap.getTaxTypeComboList");
	}

	@Override
	public List<TaxTypeDto> getTaxTypeSearchList(String paramType,
			String paramValue, Integer isFederal, Integer isEmployer,
			String state, Integer isState, Integer isLocal,
			Integer excludeBilling, Integer excludeEor) {
		logger.info("TaxTypeDaoImpl -> getTaxTypeSearchList");
		
		Map<String,String> params = new HashMap<String,String>();
		params.put("paramType",paramType);
		params.put("paramValue",paramValue);
		params.put("isFederal",isFederal+"");
		params.put("isEmployer", isEmployer+"");
		params.put("state", state);
		params.put("isState", isState+"");
		params.put("isLocal", isLocal+"");
		params.put("excludeBilling", excludeBilling+"");
		params.put("excludeEor",excludeEor+"");
		return sessionTemplate.selectList("taxTypeSqlMap.getTaxTypeSearchList", params);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
	
}
