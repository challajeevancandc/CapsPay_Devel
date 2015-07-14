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

import com.capspay.dao.setup.WcCodeDao;
import com.capspay.model.setup.WcCode;

/**
 * DB layer for cf_wc_code(WcCode) table
 * 
 * @author svangara
 * 
 */
@Repository
public class WcCodeDaoImpl implements WcCodeDao {
	private static final Logger logger = LoggerFactory
			.getLogger(WcCodeDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<WcCode> getWcCodeList() {
		logger.info("WcCodeDaoImpl -> getWcCodeList");
		return (List<WcCode>) this.sessionFactory.getCurrentSession()
				.createCriteria(WcCode.class)
				.add(Restrictions.ne("deleted", 1)).addOrder(Order.asc("id"))
				.addOrder(Order.asc("wcCode"))
				.addOrder(Order.asc("description")).list();
	}

	/**
	 * saving or update WcCode data to database .
	 */
	@Override
	public WcCode saveOrUpdateWcCode(WcCode wcCode) {
		Serializable idwcCode = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("WcCodeDaoImpl -> saveOrUpdateWcCode");
		// To update/delete WcCode if idwcCode is already exist
		if (wcCode.getId() != null) {
			logger.info("WcCodeDaoImpl -> Update WcCode");
			session.update(wcCode);
			idwcCode = wcCode.getId();
		} else { // save WcCode in case of new or copy
			logger.info("WcCodeDaoImpl -> save WcCode");
			idwcCode = session.save(wcCode);
		}
		Object obj = session.get(WcCode.class, idwcCode);
		WcCode wcCodeObj = (WcCode) obj;
		return wcCodeObj;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
