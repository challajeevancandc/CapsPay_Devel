package com.capspay.dao.setup.impl;

import java.util.ArrayList;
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
		logger.info( "FutaCreditReductionDaoImpl -> saveOrUpdateFutaCreditReduction");
		try {
			futaCreditReduction = entityManager.merge(futaCreditReduction);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return futaCreditReduction;
	}
	
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
