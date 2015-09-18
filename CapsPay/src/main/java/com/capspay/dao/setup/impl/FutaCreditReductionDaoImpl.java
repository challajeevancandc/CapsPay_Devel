package com.capspay.dao.setup.impl;

import java.text.DateFormat;
import java.text.SimpleDateFormat;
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
			futaCreditReductionList = entityManager.createNamedQuery(FutaCreditReduction.GET_FUTA_CREDIT_REDUCTION_BILLING_LIST).getResultList();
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
			if(futaCreditReduction.getDeleted() == 1 ){
				futaCreditReduction = entityManager.merge(futaCreditReduction);
			}
			else{
				Long cnt = checkFutaCreditReductionBillingExistsOrNot(futaCreditReduction);
				if (cnt > 0) {
					futaCreditReduction.setUpdateCount(-1);
				} else {
					futaCreditReduction = entityManager.merge(futaCreditReduction);
				}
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
	
		
	public Long checkFutaCreditReductionBillingExistsOrNot(FutaCreditReduction futaCreditReduction)
	{
		logger.info( "FutaCreditReductionDaoImpl -> checkFutaCreditReductionBillingExistsOrNot");
		Long cnt = 0L;
		try {
			Query query = null;
			if(futaCreditReduction.getFutaCreditReductionBillingId() == null || futaCreditReduction.getFutaCreditReductionBillingId() < 1){
				 query = entityManager.createNativeQuery("SELECT COUNT(*) 	FROM pr_futa_credit_reduction_billing t1 "
						 +"WHERE t1.STATE = :state AND t1.YEAR = :year AND t1.EFFECTIVE_DATE = :effectiveDate "
						 + "AND t1.IDFUTA_CREDIT_REDUCTION_BILLING IS NOT NULL AND t1.DELETED = 0 ");
			} else  {
				 query = entityManager.createNativeQuery("SELECT COUNT(*) 	FROM pr_futa_credit_reduction_billing t1 "
						 +"WHERE t1.STATE = :state AND t1.YEAR = :year AND t1.EFFECTIVE_DATE = :effectiveDate "
						 + "AND t1.IDFUTA_CREDIT_REDUCTION_BILLING <> :futaCreditReductionBillingId AND t1.DELETED = 0 ");
				 
					query.setParameter("futaCreditReductionBillingId", futaCreditReduction.getFutaCreditReductionBillingId());
			}
			
			query.setParameter("state", futaCreditReduction.getState());
			query.setParameter("year", futaCreditReduction.getYear());
			DateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
			String datestring = dateFormat.format(futaCreditReduction.getEffectiveDate()); 
			query.setParameter("effectiveDate", datestring);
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
