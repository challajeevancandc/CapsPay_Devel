package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.FringeTypeDao;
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

	/**
	 * Get Fringe Type list
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<FringeType> getFringeTypeList() {
		logger.info("FringeTypeDaoImpl -> getFringeTypeList");
		List<FringeType> fringeTypeList = new ArrayList<FringeType>();
		try {
			Query resultQuery = entityManager.createNamedQuery(FringeType.GET_FRINGE_TYPE_LIST);
			fringeTypeList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return fringeTypeList;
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
			e.printStackTrace();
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
			e.printStackTrace();
		}
		return fringeTypeComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
