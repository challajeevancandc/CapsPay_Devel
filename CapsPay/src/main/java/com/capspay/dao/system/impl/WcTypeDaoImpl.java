package com.capspay.dao.system.impl;

import java.io.Serializable;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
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
	@Autowired
	private SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<WcType> getAllWcTypeList(String contractType) {
		logger.info("WcTypeDaoImpl -> getAllWcTypeList");
		return (List<WcType>) this.sessionFactory.getCurrentSession()
				.createCriteria(WcType.class)
				.add(Restrictions.ne("deleted", 1))
				.add(Restrictions.eq("contractType", contractType)).list();
	}

	/**
	 * saving or update Wc Type data to database .
	 */
	@Override
	public WcType saveOrUpdateWcType(WcType wcType) {
		Serializable idWorkCompdef = null;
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
		return wcTypeObj;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}