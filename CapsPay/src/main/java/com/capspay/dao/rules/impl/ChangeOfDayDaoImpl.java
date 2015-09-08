package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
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

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get ChangeOfDay list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<ChangeOfDay> getChangeOfDayComboList() {
		List<ChangeOfDay> changeOfDayComboList = new ArrayList<ChangeOfDay>();
		logger.info("ChangeOfDayDaoImpl -> getChangeOfDayComboList");
		try {
			return (List<ChangeOfDay>) entityManager.createNamedQuery(ChangeOfDay.GET_CHANGE_OF_DAY_COMBO_LIST_BY_RULES).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return changeOfDayComboList;
		
		/*logger.info("ChangeOfDayDaoImpl -> getChangeOfDayComboList");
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
		return changeOfDayArray;*/
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
