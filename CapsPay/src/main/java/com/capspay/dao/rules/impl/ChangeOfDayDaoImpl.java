package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Projections;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.ChangeOfDayDao;
import com.capspay.model.rules.ChangeOfDay;

/**
 * DB layer for hg_change_of_day_rule(ChangeOfDay) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ChangeOfDayDaoImpl implements ChangeOfDayDao {
	private static final Logger logger = LoggerFactory
			.getLogger(ChangeOfDayDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	/**
	 * Get ChangeOfDay list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getChangeOfDayComboList() {
		logger.info("ChangeOfDayDaoImpl -> getChangeOfDayComboList");
		ArrayList<Object[]> changeOfDayArray = new ArrayList<Object[]>();
		try {
			List<Object[]> changeOfDayList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(ChangeOfDay.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("ruleName"))
									.add(Projections.property("description")))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("ruleName"))
					.addOrder(Order.asc("description")).list();
			Iterator<Object[]> it = changeOfDayList.iterator();
			while (it.hasNext()) {
				Object[] changeOfDayObj = (Object[]) it.next();
				changeOfDayArray.add(changeOfDayObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return changeOfDayArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
