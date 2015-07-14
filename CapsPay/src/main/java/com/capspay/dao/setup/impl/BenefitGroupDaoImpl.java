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

import com.capspay.dao.setup.BenefitGroupDao;
import com.capspay.model.setup.BenefitGroup;

/**
 * DB layer for cc_benefit_group(BenefitGroup) table
 * 
 * @author svangara
 * 
 */
@Repository
public class BenefitGroupDaoImpl implements BenefitGroupDao {
	private static final Logger logger = LoggerFactory
			.getLogger(BenefitGroupDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<BenefitGroup> getBenefitGroupList() {
		logger.info("BenefitGroupDaoImpl -> getBenefitGroupList");
		return (List<BenefitGroup>) this.sessionFactory.getCurrentSession()
				.createCriteria(BenefitGroup.class)
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("benefitGroup"))
				.addOrder(Order.asc("description")).list();
	}

	/**
	 * saving or update BenefitGroup data to database .
	 */
	@Override
	public BenefitGroup saveOrUpdateBenefitGroup(BenefitGroup benefitGroup) {
		Serializable idbenefitGroup = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("BenefitGroupDaoImpl -> saveOrUpdateBenefitGroup");
		// To update/delete BenefitGroup if idbenefitGroup is already exist
		if (benefitGroup.getId() != null) {
			logger.info("BenefitGroupDaoImpl -> Update BenefitGroup");
			session.update(benefitGroup);
			idbenefitGroup = benefitGroup.getId();
		} else { // save BenefitGroup in case of new or copy
			logger.info("BenefitGroupDaoImpl -> save BenefitGroup");
			idbenefitGroup = session.save(benefitGroup);
		}
		Object obj = session.get(BenefitGroup.class, idbenefitGroup);
		BenefitGroup benefitGroupObj = (BenefitGroup) obj;
		return benefitGroupObj;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
