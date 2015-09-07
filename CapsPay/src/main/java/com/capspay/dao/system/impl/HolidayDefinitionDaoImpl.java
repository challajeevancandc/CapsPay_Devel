package com.capspay.dao.system.impl;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Projections;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.HolidayDefinitionDao;
import com.capspay.model.system.HolidayDefinition;
import com.capspay.model.system.Lookup;

/**
 * DB layer for the su_holiday_def
 * 
 * @author svangara
 * 
 */
@Repository
public class HolidayDefinitionDaoImpl implements HolidayDefinitionDao {

	private static final Logger logger = LoggerFactory
			.getLogger(HolidayDefinitionDaoImpl.class);
	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<HolidayDefinition> getAllHolidayDetails() {
		logger.info("HolidayDefinitionDaoImpl -> getAllHolidayDetails");
		return (List<HolidayDefinition>) entityManager.createNamedQuery(HolidayDefinition.GET_HOLIDAY_LIST_BY_EOR);
	}

	/**
	 * saving or update holiday definition data to database .
	 */
	@Override
	public HolidayDefinition addHolidayDefinition(
			HolidayDefinition holidayDefinition) {
		logger.info("HolidayDefinitionDaoImpl -> addHolidayDefinition");

		/*Serializable idHolidayDefinition = null;
		Session session = this.sessionFactory.getCurrentSession();
		try {
			// To update/delete holiday definition if holiday definition id is
			// already exist
			if (holidayDefinition.getId() != null) {
				logger.info("HolidayDefinitionDaoImpl -> update HolidayDefinition");
				session.update(holidayDefinition);
				idHolidayDefinition = holidayDefinition.getId();
			} else { // save holiday definition in case of new or copy
				logger.info("HolidayDefinitionDaoImpl -> save HolidayDefinition");
				idHolidayDefinition = session.save(holidayDefinition);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(HolidayDefinition.class, idHolidayDefinition);
		HolidayDefinition holidayDefinitionObj = (HolidayDefinition) obj;
		return holidayDefinitionObj;*/
		return null;
	}

	/**
	 * to get the all HolidayDefinition combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<HolidayDefinition> getHolidayDefinitionComboList(String filterParam) {
		List<HolidayDefinition> holidayArray = new ArrayList<HolidayDefinition>();
		logger.info("HolidayDefinitionDaoImpl -> getHolidayDefinitionComboList");
		try {
			return (List<HolidayDefinition>) entityManager.createNamedQuery(HolidayDefinition.GET_HOLIDAY_COMBO_LIST);
			/*List<Object[]> holidayList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(HolidayDefinition.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("holidayCode"))
									.add(Projections.property("holidayName"))
									.add(Projections.property("holidayOrder")))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("holidayOrder")).list();
			Iterator<Object[]> it = holidayList.iterator();
			while (it.hasNext()) {
				Object[] holidayObj = (Object[]) it.next();
				holidayArray.add(holidayObj);
			}*/
		} catch (Exception e) {
			e.printStackTrace();
		}
		return holidayArray;
	}

}
