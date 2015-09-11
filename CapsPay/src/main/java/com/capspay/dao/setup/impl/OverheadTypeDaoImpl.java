package com.capspay.dao.setup.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.OverheadTypeDao;
import com.capspay.model.setup.OverheadType;

/**
 * DB layer for cc_overhead_type(Overhead Type) table
 * 
 * @author pdevi
 * 
 */
@Repository
public class OverheadTypeDaoImpl implements OverheadTypeDao {
	private static final Logger logger = LoggerFactory.getLogger(OverheadTypeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<OverheadType> getOverheadTypeList(Long eorId) {
		logger.info("OverheadTypeDaoImpl -> getOverheadTypeList");
		return (List<OverheadType>) entityManager.createNamedQuery(OverheadType.GET_OVERHEAD_TYPE_LIST).getResultList();
	}

	/**
	 * saving or update OverheadType data to database .
	 */
	@Override
	public OverheadType saveOrUpdateOverheadType(OverheadType overheadType) {
		logger.info("OverheadTypeDaoImpl -> saveOrUpdateOverheadType");
		overheadType= entityManager.merge(overheadType);
		return overheadType;
	}

	/**
	 * to get the all OverheadType combo list based on eor id
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<OverheadType> getOverheadTypeComboList(Long eorId, String filterParam) {
		logger.info("OverheadTypeDaoImpl -> getOverheadTypeComboList");
		try {
			return (List<OverheadType>) entityManager.createNamedQuery(OverheadType.GET_OVERHEAD_TYPE_COMBO_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}

		return null;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
