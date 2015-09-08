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
		try {
			// To update/delete WcGroup if idwcGroup is already exist
			if (wcGroup.getWcGroupId() != null) {
				logger.info("WcGroupDaoImpl -> Update WcGroup");
				session.update(wcGroup);
				idwcGroup = wcGroup.getWcGroupId();
			} else { // save WcGroup in case of new or copy
				logger.info("WcGroupDaoImpl -> save WcGroup");
				idwcGroup = session.save(wcGroup);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(WcGroup.class, idwcGroup);
		WcGroup wcGroupObj = (WcGroup) obj;
		return wcGroupObj;
	}

	/**
	 * to get the all WcGroup combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getWcGroupComboList(String filterParam) {
		ArrayList<Object[]> wcGroupArray = new ArrayList<Object[]>();
		logger.info("WcGroupDaoImpl -> getWcGroupComboList");
		try {
			List<Object[]> wcGroupList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(WcGroup.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("wcGroupId"))
									.add(Projections.property("wcGroup"))
									.add(Projections.property("description"))
									.add(Projections.property("isExcludeCorp")))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("wcGroup")).list();
			Iterator<Object[]> it = wcGroupList.iterator();
			while (it.hasNext()) {
				Object[] wcGroupObj = (Object[]) it.next();
				wcGroupArray.add(wcGroupObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return wcGroupArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
