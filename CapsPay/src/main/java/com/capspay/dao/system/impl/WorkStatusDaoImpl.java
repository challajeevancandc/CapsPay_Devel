package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.ProjectionList;
import org.hibernate.criterion.Projections;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.WorkStatusDao;
import com.capspay.model.system.WorkStatus;

/**
 * DB layer for the su_work_status table
 * 
 * @author svangara
 * 
 */

@Repository
public class WorkStatusDaoImpl implements WorkStatusDao {

	private static final Logger logger = LoggerFactory
			.getLogger(WorkStatusDaoImpl.class);
	@Autowired
	private SessionFactory sessionFactory;

	/**
	 * to get the all Work Status List By Distinct Status
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getWorkStatusComboListByDistinctStatus(
			String filterParam) {
		ArrayList<Object[]> workStatusArray = new ArrayList<Object[]>();
		logger.info("WorkStatusDaoImpl -> getWorkStatusComboListByDistinctStatus");
		try {
			ProjectionList projectionList = Projections.projectionList();
			// projectionList.add(Projections.property("id"));
			projectionList.add(Projections.property("workStatusDesc"));
			projectionList.add(Projections.property("workStatus"));

			List<Object[]> workStatusList = this.sessionFactory
					.getCurrentSession().createCriteria(WorkStatus.class)
					.setProjection(Projections.distinct(projectionList))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("workStatusDesc")).list();
			Iterator<Object[]> it = workStatusList.iterator();
			while (it.hasNext()) {
				Object[] workStatusObj = (Object[]) it.next();
				workStatusArray.add(workStatusObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return workStatusArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}