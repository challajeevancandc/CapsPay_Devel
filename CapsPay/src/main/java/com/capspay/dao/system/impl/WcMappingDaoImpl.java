package com.capspay.dao.system.impl;

import java.util.List;

import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.WcMappingDao;
import com.capspay.model.system.WcMapping;

/**
 * DB layer for the ax_work_comp_mapping table
 * 
 * @author svangara
 * 
 */
@Repository
public class WcMappingDaoImpl implements WcMappingDao {
	private static final Logger logger = LoggerFactory
			.getLogger(WcMappingDaoImpl.class);
	@Autowired
	private SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<WcMapping> getAllWcMappingList(Long idaxWorkCompDef) {
		logger.info("WcMappingDaoImpl -> getAllWcMappingList");
		return (List<WcMapping>) this.sessionFactory.getCurrentSession()
				.createCriteria(WcMapping.class)
				.add(Restrictions.ne("deleted", 1))
				.add(Restrictions.eq("idaxWorkCompDef", idaxWorkCompDef))
				.addOrder(Order.asc("state"))
				.addOrder(Order.asc("amWcompCode")).list();
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
