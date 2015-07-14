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
		// To update/delete OverheadType if idoverheadType is already exist
		if (overheadType.getId() != null) {
			logger.info("OverheadTypeDaoImpl -> Update OverheadType");
			session.update(overheadType);
			idoverheadType = overheadType.getId();
		} else { // save OverheadType in case of new or copy
			logger.info("OverheadTypeDaoImpl -> save OverheadType");
			idoverheadType = session.save(overheadType);
		}
		Object obj = session.get(OverheadType.class, idoverheadType);
		OverheadType overheadTypeObj = (OverheadType) obj;
		return overheadTypeObj;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
