package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.DeductionLimitDao;
import com.capspay.model.common.DeductionClass;
import com.capspay.model.setup.DeductionLimit;

@Repository
public class DeductionLimitDaoImpl implements DeductionLimitDao {
	
	private static final Logger logger = LoggerFactory.getLogger(DeductionLimitDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	/**
	 * get all DeductionLimit values from database and assign it to list of
	 * DeductionLimit dtos.
	 */

	@SuppressWarnings("unchecked")
	@Override
	public List<DeductionLimit> getDeductionLimitList() {
		logger.info("DeductionLimitDaoImpl -> getDeductionLimitList");
		List<DeductionLimit> deductionLimits = new ArrayList<DeductionLimit>();
		Query query = null;
		try {
			query = entityManager.createNamedQuery(DeductionLimit.GET_DEDUCTION_LIMIT_LIST);
			deductionLimits = query.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return deductionLimits;
	}
	
	/**
	 * adding/updating/deleting  DeductionLimit values to database.
	 */

	@Override
	public DeductionLimit saveOrUpateDeductionLimit(DeductionLimit deductionLimit) {
		logger.info("DeductionLimitDaoImpl -> saveOrUpateDeductionLimit");
		try {
			deductionLimit = entityManager.merge(deductionLimit);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return deductionLimit;
	}

	/**
	 * Get DeductionClass information based upon symmetryTaxId
	 */
	
	@Override
	public DeductionClass getDeductionClassById(final Long symmetryTaxId){
		logger.info("DeductionLimitDaoImpl -> getDeductionClassById");
		DeductionClass deductionClass = new DeductionClass();
		try {
			deductionClass = (DeductionClass)entityManager.find(DeductionClass.class, symmetryTaxId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return deductionClass;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
