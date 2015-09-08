package com.capspay.dao.system.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.WcTypeDao;
import com.capspay.model.system.WcType;

/**
 * DB layer for the ax_work_comp_def table
 * 
 * @author svangara
 * 
 */

@Repository
public class WcTypeDaoImpl implements WcTypeDao {

	private static final Logger logger = LoggerFactory
			.getLogger(WcTypeDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<WcType> getAllWcTypeList(String contractType) {

		logger.info("WcTypeDaoImpl -> getAllWcTypeList");
		Query query = entityManager.createNamedQuery(WcType.GET_WC_TYPE_LIST, WcType.class);
		query.setParameter("contractType", contractType);
		return (List<WcType>) query.getResultList();

		/*
		 * return (List<WcType>) this.sessionFactory.getCurrentSession()
		 * .createCriteria(WcType.class) .add(Restrictions.ne("deleted", 1))
		 * .add(Restrictions.eq("contractType", contractType)).list();
		 */
	}

	/**
	 * saving or update Wc Type data to database .
	 */
	@Override
	public WcType saveOrUpdateWcType(WcType wcType) {
		/*Serializable idWorkCompdef = null;
		logger.info("WcTypeDaoImpl -> saveOrUpdateWcType");
		Session session = this.sessionFactory.getCurrentSession();
		try {
			// To update/delete wctype if id is already exist
			if (wcType.getId() != null) {
				logger.info("WcTypeDaoImpl -> update WcType");
				session.update(wcType);
				idWorkCompdef = wcType.getId();
			} else { // save wctype in case of new or copy
				logger.info("WcTypeDaoImpl -> save WcType");
				idWorkCompdef = session.save(wcType);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(WcType.class, idWorkCompdef);
		WcType wcTypeObj = (WcType) obj;
		return wcTypeObj;*/
		return null;
	}

}