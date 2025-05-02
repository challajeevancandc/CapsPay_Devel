package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import com.capspay.dto.setup.FutaCreditReductionBCRDto;
import com.capspay.model.setup.FutaCreditReductionBCRBilling;
import com.capspay.utils.CommonUtil;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.FutaCreditReductionDao;
import com.capspay.model.setup.FutaCreditReduction;

/**
 * 
 * @author pdevi
 * 
 */
@Repository
public class FutaCreditReductionDaoImpl implements FutaCreditReductionDao {

	private static final Logger logger = LoggerFactory.getLogger(FutaCreditReductionDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	@SuppressWarnings("unchecked")
	public List<FutaCreditReduction> getFutaCreditReductionList() {
		List<FutaCreditReduction> futaCreditReductionList = new ArrayList<FutaCreditReduction>();
		logger.info("FutaCreditReductionDaoImpl -> getFutaCreditReductionList");
		futaCreditReductionList = entityManager.createNamedQuery(FutaCreditReduction.GET_FUTA_CREDIT_REDUCTION_BILLING_LIST).getResultList();
		return futaCreditReductionList;
	}

	@Override
	public FutaCreditReduction saveOrUpdateFutaCreditReduction(FutaCreditReduction futaCreditReduction) {
		logger.info("FutaCreditReductionDaoImpl -> saveOrUpdateFutaCreditReduction");
		if (futaCreditReduction.getDeleted() == 1) {
			futaCreditReduction = entityManager.merge(futaCreditReduction);
		} else {
			Integer cnt = checkFutaCreditReductionBillingExistsOrNot(futaCreditReduction);
			if (cnt > 0) {
				futaCreditReduction.setUpdateCount(-1);
			} else {
				futaCreditReduction = entityManager.merge(futaCreditReduction);
			}
		}
		return futaCreditReduction;
	}

	public Integer checkFutaCreditReductionBillingExistsOrNot(FutaCreditReduction futaCreditReduction) {
		logger.info("FutaCreditReductionDaoImpl -> checkFutaCreditReductionBillingExistsOrNot");
		Integer cnt = 0;

		Query query = null;
		if (futaCreditReduction.getFutaCreditReductionBillingId() == null || futaCreditReduction.getFutaCreditReductionBillingId() < 1) {
			query = entityManager.createNativeQuery("SELECT COUNT(*) FROM capspay.pr_futa_credit_reduction_billing t1 "
							+ "WHERE t1.state = :state AND t1.year = :year AND t1.effective_date = :effectiveDate "
							+ "AND t1.futa_credit_reduction_billing_id IS NOT NULL AND t1.is_deleted = 0 ");
		} else {
			query = entityManager.createNativeQuery("SELECT COUNT(*) FROM capspay.pr_futa_credit_reduction_billing t1 "
							+ "WHERE t1.state = :state AND t1.year = :year AND t1.effective_date = :effectiveDate "
							+ "AND t1.futa_credit_reduction_billing_id <> :futaCreditReductionBillingId AND t1.is_deleted = 0 ");

			query.setParameter("futaCreditReductionBillingId", futaCreditReduction.getFutaCreditReductionBillingId());
		}

		query.setParameter("state", futaCreditReduction.getState());
		query.setParameter("year", futaCreditReduction.getYear());
		String dateString = futaCreditReduction.getEffectiveDate();
		query.setParameter("effectiveDate", dateString);
		cnt =  (Integer) query.getSingleResult();
		return cnt;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	@Override
	public List<FutaCreditReductionBCRDto> getFutaCreditReductionBCRBillingList() {
		logger.info("FutaCreditReductionDaoImpl -> getFutaCreditReductionBCRBillingList");
		return sessionTemplate.selectList("futaCreditReductionBCRSqlMap.getFutaCreditReductionBCRBillingList");
	}

	@Override
	public FutaCreditReductionBCRBilling saveOrUpdateFutaCreditReductionBCR(FutaCreditReductionBCRBilling futaCreditReductionBCRBilling) {
		if (CommonUtil.nullCheck(futaCreditReductionBCRBilling.getDeleted()) == 1) {
			futaCreditReductionBCRBilling = entityManager.merge(futaCreditReductionBCRBilling);
		} else {
			Integer count = checkFutaCreditReductionBCRBillingExistsOrNot(futaCreditReductionBCRBilling);
			if (count > 0) {
				futaCreditReductionBCRBilling.setUpdateCount(-1);
			} else {
				futaCreditReductionBCRBilling = entityManager.merge(futaCreditReductionBCRBilling);
			}
		}
		return futaCreditReductionBCRBilling;
	}

	public Integer checkFutaCreditReductionBCRBillingExistsOrNot(FutaCreditReductionBCRBilling futaCreditReductionBCRBilling) {
		Integer cnt = 0;
		Query query = null;
		if (CommonUtil.nullCheck(futaCreditReductionBCRBilling.getFutaCreditReductionBCRBillingId()) < 1) {
			query = entityManager.createNativeQuery("SELECT COUNT(*) FROM CapsPay.Pr_Futa_Credit_Reduction_BCR_Billing t1 "
					+ "WHERE t1.State = :state AND t1.Year = :year AND t1.Effective_Date = :effectiveDate "
					+ "AND t1.Futa_Credit_Reduction_BCR_Billing_Id IS NOT NULL AND t1.Is_Deleted = 0 ");
		} else {
			query = entityManager.createNativeQuery("SELECT COUNT(*) FROM CapsPay.Pr_Futa_Credit_Reduction_BCR_Billing t1 "
					+ "WHERE t1.State = :state AND t1.Year = :year AND t1.Effective_Date = :effectiveDate "
					+ "AND t1.Futa_Credit_Reduction_BCR_Billing_Id <> :futaCreditReductionBCRBillingId AND t1.Is_Deleted = 0 ");

			query.setParameter("futaCreditReductionBCRBillingId", futaCreditReductionBCRBilling.getFutaCreditReductionBCRBillingId());
		}

		query.setParameter("state", futaCreditReductionBCRBilling.getState());
		query.setParameter("year", futaCreditReductionBCRBilling.getYear());
		String dateString = futaCreditReductionBCRBilling.getEffectiveDate();
		query.setParameter("effectiveDate", dateString);
		cnt =  (Integer) query.getSingleResult();
		return cnt;
	}
}