package com.capspay.dao.setup.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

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
	private static final Logger logger = LoggerFactory
			.getLogger(FutaCreditReductionDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<FutaCreditReduction> getFutaCreditReductionList() {
		logger.info("FutaCreditReductionDaoImpl -> getFutaCreditReductionList");
		return (List<FutaCreditReduction>) entityManager.createNamedQuery(FutaCreditReduction.GET_FUTA_CREDIT_REDUCTION_LIST).getResultList();
		/*
		 * return (List<FutaCreditReduction>) this.sessionFactory
		 * .getCurrentSession().createCriteria(FutaCreditReduction.class)
		 * .add(Restrictions.ne("deleted", 1))
		 * .addOrder(Order.asc("state")).addOrder(Order.asc("year"))
		 * .addOrder(Order.asc("effectiveDate"))
		 * .addOrder(Order.asc("updateDatetime")).list();
		 */
	}

	/**
	 * saving or update FutaCreditReduction data to database .
	 */
	@Override
	public FutaCreditReduction saveOrUpdateFutaCreditReduction(
			FutaCreditReduction futaCreditReduction) {
		/*
		 * Serializable idfutaCreditReduction = null; Session session =
		 * this.sessionFactory.getCurrentSession(); logger.info(
		 * "FutaCreditReductionDaoImpl -> saveOrUpdateFutaCreditReduction"); try
		 * { // To update/delete FutaCreditReduction if idfutaCreditReduction is
		 * // already exist if (futaCreditReduction.getId() != null) {
		 * logger.info
		 * ("FutaCreditReductionDaoImpl -> Update FutaCreditReduction");
		 * session.update(futaCreditReduction); idfutaCreditReduction =
		 * futaCreditReduction.getId(); } else { // save FutaCreditReduction in
		 * case of new or copy
		 * logger.info("FutaCreditReductionDaoImpl -> save FutaCreditReduction"
		 * ); Date today = new Date();
		 * futaCreditReduction.setCreateDatetime(today); idfutaCreditReduction =
		 * session.save(futaCreditReduction); } } catch (Exception e) {
		 * e.printStackTrace(); } Object obj =
		 * session.get(FutaCreditReduction.class, idfutaCreditReduction);
		 * FutaCreditReduction futaCreditReductionObj = (FutaCreditReduction)
		 * obj;
		 */
		return null;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
