package com.capspay.dao.setup.impl;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Projections;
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
		Serializable wcCodeId = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("WcCodeDaoImpl -> saveOrUpdateWcCode");
		try {
			// To update/delete WcCode if idwcCode is already exist
			if (wcCode.getWcCodeId() != null) {
				logger.info("WcCodeDaoImpl -> Update WcCode");
				session.update(wcCode);
				wcCodeId = wcCode.getWcCodeId();
			} else { // save WcCode in case of new or copy
				logger.info("WcCodeDaoImpl -> save WcCode");
				wcCodeId = session.save(wcCode);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(WcCode.class, wcCodeId);
		WcCode wcCodeObj = (WcCode) obj;
		return wcCodeObj;
	}

	/**
	 * to get the all WcCode combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getWcCodeComboList(String filterParam) {
		ArrayList<Object[]> wcCodeArray = new ArrayList<Object[]>();
		logger.info("WcCodeDaoImpl -> getWcCodeComboList");
		try {
			List<Object[]> wcCodeList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(WcCode.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("wcCode"))
									.add(Projections.property("description")))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("wcCode"))
					.addOrder(Order.asc("description")).list();
			Iterator<Object[]> it = wcCodeList.iterator();
			while (it.hasNext()) {
				Object[] wcCodeObj = (Object[]) it.next();
				wcCodeArray.add(wcCodeObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return wcCodeArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
