package com.capspay.dao.common.impl;

import java.util.List;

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

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
	
}
