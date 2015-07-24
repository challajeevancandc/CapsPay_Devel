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

import com.capspay.dao.setup.CostGroupDao;
import com.capspay.model.setup.CostGroup;

/**
 * DB layer for cc_cost_group(CostGroup) table
 * 
 * @author svangara
 * 
 */
@Repository
public class CostGroupDaoImpl implements CostGroupDao {
	private static final Logger logger = LoggerFactory
			.getLogger(CostGroupDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<CostGroup> getCostGroupList(Long ideor) {
		logger.info("CostGroupDaoImpl -> getCostGroupList");
		return (List<CostGroup>) this.sessionFactory.getCurrentSession()
				.createCriteria(CostGroup.class)
				.add(Restrictions.ne("deleted", 1))
				.add(Restrictions.eq("ideor", ideor))
				.addOrder(Order.asc("costGroup"))
				.addOrder(Order.asc("description"))
				.addOrder(Order.asc("acctType")).list();
	}

	/**
	 * saving or update CostGroup data to database .
	 */
	@Override
	public CostGroup saveOrUpdateCostGroup(CostGroup costGroup) {
		Serializable idcostgroup = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("CostGroupDaoImpl -> saveOrUpdateCostGroup");
		try {
			// To update/delete CostGroup if idcostgroup is already exist
			if (costGroup.getId() != null) {
				logger.info("CostGroupDaoImpl -> Update CostGroup");
				session.update(costGroup);
				idcostgroup = costGroup.getId();
			} else { // save CostGroup in case of new or copy
				logger.info("CostGroupDaoImpl -> save CostGroup");
				idcostgroup = session.save(costGroup);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(CostGroup.class, idcostgroup);
		CostGroup costGroupObj = (CostGroup) obj;
		return costGroupObj;
	}

	/**
	 * to get the all CostGroup combo list based on eor id
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getCostGroupComboList(Long ideor, String filterParam) {
		ArrayList<Object[]> costGroupArray = new ArrayList<Object[]>();
		logger.info("CostGroupDaoImpl -> getCostGroupComboList");
		try {
			List<Object[]> costGroupList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(CostGroup.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("costGroup"))
									.add(Projections.property("description"))
									.add(Projections.property("acctType")))
					.add(Restrictions.eq("ideor", ideor))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("costGroup")).list();
			Iterator<Object[]> it = costGroupList.iterator();
			while (it.hasNext()) {
				Object[] costGroupObj = (Object[]) it.next();
				costGroupArray.add(costGroupObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return costGroupArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
