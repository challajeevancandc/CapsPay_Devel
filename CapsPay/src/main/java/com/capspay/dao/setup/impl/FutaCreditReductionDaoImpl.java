package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.FutaCreditReductionDao;
import com.capspay.model.setup.FutaCreditReduction;

/**
 * DB layer for pr_futa_credit_reduction(FutaCreditReduction) table
 * 
 * @author pdevi
 * 
 */
@Repository
public class FutaCreditReductionDaoImpl implements FutaCreditReductionDao {
	
	private static final Logger logger = LoggerFactory.getLogger(FutaCreditReductionDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<FutaCreditReduction> getFutaCreditReductionList() {
		List<FutaCreditReduction> futaCreditReductionList = new ArrayList<FutaCreditReduction>();
		logger.info("FutaCreditReductionDaoImpl -> getFutaCreditReductionList");
		try {
			futaCreditReductionList = entityManager.createNamedQuery(FutaCreditReduction.GET_FUTA_CREDIT_REDUCTION_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return futaCreditReductionList;
	}

	/**
	 * saving or update FutaCreditReduction data to database .
	 */
	@Override
	public FutaCreditReduction saveOrUpdateFutaCreditReduction(FutaCreditReduction futaCreditReduction) {
		
		logger.info( "FutaCreditReductionDaoImpl -> saveOrUpdateFutaCreditReduction");
		try {
			if(futaCreditReduction.getFutaCreditReductionId() == null || futaCreditReduction.getFutaCreditReductionId() < 1){
				Long cnt = checkFutaCreditReduction(futaCreditReduction);
				if(cnt > 0){
					futaCreditReduction.setUpdateCount(-2);
				}else{
					futaCreditReduction = entityManager.merge(futaCreditReduction);
				}
			}
			else{
				futaCreditReduction = entityManager.merge(futaCreditReduction);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return futaCreditReduction;
	}
	
	/**
	 * This method is used to check FutaCreditReduction already exist or not before creating new one
	 * @param wcGroup
	 * @return
	 */
	
	public Long checkFutaCreditReduction(FutaCreditReduction futaCreditReduction)
	{
		logger.info( "FutaCreditReductionDaoImpl -> checkFutaCreditReduction");
		Long cnt = 0L;
		try {
			Query query = entityManager.createNamedQuery(FutaCreditReduction.CHECK_FUTA_CREDIT_REDUCTION);
			query.setParameter("state", futaCreditReduction.getState());
			query.setParameter("year", futaCreditReduction.getYear());
			query.setParameter("effectiveDate", futaCreditReduction.getEffectiveDate());
			cnt = ((Number) query.getSingleResult()).longValue();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return cnt;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
