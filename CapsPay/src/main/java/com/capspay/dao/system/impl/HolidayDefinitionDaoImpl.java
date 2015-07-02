package com.capspay.dao.system.impl;

import java.io.Serializable;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.HolidayDefinitionDao;
import com.capspay.model.system.HolidayDefinition;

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
	@Autowired
	private SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<HolidayDefinition> getAllHolidayDetails() {
		logger.info("HolidayDefinitionDaoImpl -> getAllHolidayDetails");
		return (List<HolidayDefinition>) this.sessionFactory
				.getCurrentSession().createCriteria(HolidayDefinition.class)
				.add(Restrictions.eq("deleted", 0)).list();
	}

	/**
	 * saving or update holiday definition data to database .
	 */
	@Override
	public HolidayDefinition addHolidayDefinition(
			HolidayDefinition holidayDefinition) {
		logger.info("HolidayDefinitionDaoImpl -> addHolidayDefinition");

		Serializable idHolidayDefinition = null;
		Session session = this.sessionFactory.getCurrentSession();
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
		Object obj = session.get(HolidayDefinition.class, idHolidayDefinition);
		HolidayDefinition holidayDefinitionObj = (HolidayDefinition) obj;
		return holidayDefinitionObj;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
