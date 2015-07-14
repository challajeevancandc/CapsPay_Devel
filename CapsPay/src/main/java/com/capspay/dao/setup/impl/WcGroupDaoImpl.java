package com.capspay.dao.setup.impl;

import java.io.Serializable;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.WcGroupDao;
import com.capspay.model.setup.WcGroup;

/**
 * DB layer for cf_wc_group(WcGroup) table
 * 
 * @author svangara
 * 
 */
@Repository
public class WcGroupDaoImpl implements WcGroupDao {
	private static final Logger logger = LoggerFactory
			.getLogger(WcGroupDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<WcGroup> getWcGroupList() {
		logger.info("WcGroupDaoImpl -> getWcGroupList");
		return (List<WcGroup>) this.sessionFactory.getCurrentSession()
				.createCriteria(WcGroup.class)
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("wcGroup"))
				.addOrder(Order.asc("description"))
				.addOrder(Order.asc("revGlAcct")).list();
	}

	/**
	 * saving or update WcGroup data to database .
	 */
	@Override
	public WcGroup saveOrUpdateWcGroup(WcGroup wcGroup) {
		Serializable idwcGroup = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("WcGroupDaoImpl -> saveOrUpdateWcGroup");
		// To update/delete WcGroup if idwcGroup is already exist
		if (wcGroup.getId() != null) {
			logger.info("WcGroupDaoImpl -> Update WcGroup");
			session.update(wcGroup);
			idwcGroup = wcGroup.getId();
		} else { // save WcGroup in case of new or copy
			logger.info("WcGroupDaoImpl -> save WcGroup");
			idwcGroup = session.save(wcGroup);
		}
		Object obj = session.get(WcGroup.class, idwcGroup);
		WcGroup wcGroupObj = (WcGroup) obj;
		return wcGroupObj;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
