package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.FringeTypeDao;
import com.capspay.dto.rules.FringeTypeDto;
import com.capspay.model.rules.FringeType;

/**
 * DB layer for fr_fringe_type(FringeType) table
 * 
 * @author svangara
 * 
 */
@Repository
public class FringeTypeDaoImpl implements FringeTypeDao {
	private static final Logger logger = LoggerFactory.getLogger(FringeTypeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * Get Fringe Type list
	 */
	@Override
	public List<FringeTypeDto> getFringeTypeList() {
		logger.info("FringeTypeDaoImpl -> getFringeTypeList");
		return sessionTemplate.selectList("fringeTypeSqlMap.getFringeTypeList");
	}

	/**
	 * saving or update FringeType data to database .
	 */
	@Override
	public FringeType saveOrUpdateFringeType(FringeType fringeType) {
		logger.info("FringeTypeDaoImpl -> saveOrUpdateFringeType");
		try {
			fringeType = entityManager.merge(fringeType);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return fringeType;
	}

	/**
	 * Get Fringe Type list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<FringeType> getFringeTypeComboList() {
		List<FringeType> fringeTypeComboList = new ArrayList<FringeType>();
		logger.info("FringeTypeDaoImpl -> getFringeTypeComboList");
		try {
			Query resultQuery = entityManager.createNamedQuery(FringeType.GET_FRINGE_TYPE_COMBO_LIST);
			fringeTypeComboList =  resultQuery.getResultList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return fringeTypeComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
