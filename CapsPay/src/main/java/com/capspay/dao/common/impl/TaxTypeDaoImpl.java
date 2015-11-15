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
import com.capspay.dto.common.TaxTypeSearchDto;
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
	public List<TaxTypeSearchDto> getTaxTypeSearchList(String paramType,
			String paramValue, Integer isFederal, Integer isEmployer,
			String state, Integer isState, Integer isLocal,
			Integer excludeBilling, Integer excludeEor) {
		logger.info("TaxTypeDaoImpl -> getTaxTypeSearchList");
		String column = "t1."+paramType;
		StringBuffer buf = new StringBuffer(" AND ").append(column).append(" LIKE '").append(paramValue).append("%' ");
		if (isFederal == 1) {
			buf.append(" AND t1.is_fed = 1 ");
		}
		if (isEmployer == 1) {
			buf.append(" AND t1.is_employer = 1 ");
		}
		if (excludeBilling == 1) {
			buf.append(" AND t1.exclude_billing = 1 ");
		}
		if (excludeEor == 1) {
			buf.append(" AND t1.exclude_eor = 1 ");
		}
		if(isState == 1) {
			buf.append(" AND t1.is_state = 1 AND state = '").append(state).append("' ");
		}

		if(isLocal == 1) {
			buf.append(" AND t1.is_local = 1 AND state = '").append(state).append("' ");
		}
		System.out.println(buf.toString());
		System.out.println(column);
		Map<String,String> params = new HashMap<String,String>();
		params.put("column",column);
		params.put("whereClause",buf.toString());
		return sessionTemplate.selectList("taxTypeSqlMap.getTaxTypeSearchList", params);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
	
}
