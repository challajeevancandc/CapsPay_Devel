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

import com.capspay.dao.setup.OverheadTypeDao;
import com.capspay.model.setup.OverheadType;

/**
 * DB layer for cc_overhead_type(Overhead Type) table
 * 
 * @author svangara
 * 
 */
@Repository
public class OverheadTypeDaoImpl implements OverheadTypeDao {
	private static final Logger logger = LoggerFactory
			.getLogger(OverheadTypeDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<OverheadType> getOverheadTypeList(Long ideor) {
		logger.info("OverheadTypeDaoImpl -> getOverheadTypeList");
		return (List<OverheadType>) this.sessionFactory.getCurrentSession()
				.createCriteria(OverheadType.class)
				.add(Restrictions.ne("deleted", 1))
				.add(Restrictions.eq("ideor", ideor))
				.addOrder(Order.asc("overheadType"))
				.addOrder(Order.asc("description")).list();
	}

	/**
	 * saving or update OverheadType data to database .
	 */
	@Override
	public OverheadType saveOrUpdateOverheadType(OverheadType overheadType) {
		Serializable idoverheadType = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("OverheadTypeDaoImpl -> saveOrUpdateOverheadType");
		try {
			// To update/delete OverheadType if idoverheadType is already exist
			if (overheadType.getId() != null) {
				logger.info("OverheadTypeDaoImpl -> Update OverheadType");
				session.update(overheadType);
				idoverheadType = overheadType.getId();
			} else { // save OverheadType in case of new or copy
				logger.info("OverheadTypeDaoImpl -> save OverheadType");
				idoverheadType = session.save(overheadType);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(OverheadType.class, idoverheadType);
		OverheadType overheadTypeObj = (OverheadType) obj;
		return overheadTypeObj;
	}

	/**
	 * to get the all OverheadType combo list based on eor id
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getOverheadTypeComboList(Long ideor,
			String filterParam) {
		ArrayList<Object[]> overheadTypeArray = new ArrayList<Object[]>();
		logger.info("OverheadTypeDaoImpl -> getOverheadTypeComboList");
		try {
			List<Object[]> overheadTypeList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(OverheadType.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("overheadType"))
									.add(Projections.property("description")))
					.add(Restrictions.eq("ideor", ideor))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("overheadType")).list();
			Iterator<Object[]> it = overheadTypeList.iterator();
			while (it.hasNext()) {
				Object[] overheadTypeObj = (Object[]) it.next();
				overheadTypeArray.add(overheadTypeObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return overheadTypeArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
